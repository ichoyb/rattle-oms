//! Pure dual-version order state transitions and exposure projections.
//!
//! Models FIX / NautilusTrader total-quantity semantics (`rem = total_qty - cum_filled`)
//! with an optional unacknowledged pending amendment. Every transition function is pure
//! and returns a candidate [`OrderReservation`] without touching ledger state.

use crate::types::{DenyReason, NotionalRaw, OrderSide, PriceRaw, QuantityRaw, calc_notional};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u8)]
pub enum ReservationStatus {
    Empty = 0,
    Active = 1,
    Filled = 2,
    Canceled = 3,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PendingAmend {
    pub price: PriceRaw,
    pub target_total_qty: QuantityRaw,
}

/// Exact contribution of a single order slot to the global [`super::ledger::RiskLedger`].
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct OrderExposure {
    pub side: OrderSide,
    pub qty: u128,
    pub notional: NotionalRaw,
    pub active: bool,
    pub reduce_only: bool,
}

impl OrderExposure {
    pub const ZERO: Self = Self {
        side: OrderSide::Buy,
        qty: 0,
        notional: 0,
        active: false,
        reduce_only: false,
    };
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct OrderReservation {
    pub status: ReservationStatus,
    pub side: OrderSide,
    pub reduce_only: bool,
    pub confirmed_price: PriceRaw,
    pub confirmed_total_qty: QuantityRaw,
    pub cum_filled_qty: QuantityRaw,
    pub pending_amend: Option<PendingAmend>,
}

impl OrderReservation {
    pub const fn empty() -> Self {
        Self {
            status: ReservationStatus::Empty,
            side: OrderSide::Buy,
            reduce_only: false,
            confirmed_price: 0,
            confirmed_total_qty: 0,
            cum_filled_qty: 0,
            pending_amend: None,
        }
    }

    pub const fn new_active(
        side: OrderSide,
        price: PriceRaw,
        qty: QuantityRaw,
        reduce_only: bool,
    ) -> Self {
        Self {
            status: ReservationStatus::Active,
            side,
            reduce_only,
            confirmed_price: price,
            confirmed_total_qty: qty,
            cum_filled_qty: 0,
            pending_amend: None,
        }
    }

    #[inline]
    pub const fn confirmed_rem_qty(&self) -> QuantityRaw {
        self.confirmed_total_qty.saturating_sub(self.cum_filled_qty)
    }

    #[inline]
    pub const fn pending_rem_qty(&self) -> QuantityRaw {
        match self.pending_amend {
            Some(p) => p.target_total_qty.saturating_sub(self.cum_filled_qty),
            None => 0,
        }
    }

    /// Computes the exact worst-case exposure across confirmed + pending versions.
    /// Only permanently `reduce_only` orders are exempt from notional reserve.
    #[inline]
    pub const fn exposure(&self) -> OrderExposure {
        if !matches!(self.status, ReservationStatus::Active) {
            return OrderExposure::ZERO;
        }
        let c_rem = self.confirmed_rem_qty();
        let p_rem = self.pending_rem_qty();
        let qty = if c_rem >= p_rem {
            c_rem as u128
        } else {
            p_rem as u128
        };
        let notional = if self.reduce_only {
            0
        } else {
            let c_notional = calc_notional(self.confirmed_price, c_rem);
            let p_notional = match self.pending_amend {
                Some(p) => calc_notional(p.price, p_rem),
                None => 0,
            };
            if c_notional >= p_notional {
                c_notional
            } else {
                p_notional
            }
        };
        OrderExposure {
            side: self.side,
            qty,
            notional,
            active: true,
            reduce_only: self.reduce_only,
        }
    }

    #[inline]
    pub const fn with_pending_amend(
        mut self,
        price: PriceRaw,
        target_total_qty: QuantityRaw,
    ) -> Self {
        self.pending_amend = Some(PendingAmend {
            price,
            target_total_qty,
        });
        self
    }

    /// FIX C.3.c: clamps `confirmed_total_qty` to `max(target_total_qty, cum_filled_qty)`.
    #[inline]
    pub fn with_modify_accepted(mut self) -> Result<Self, DenyReason> {
        if self.status != ReservationStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        let Some(pending) = self.pending_amend.take() else {
            return Err(DenyReason::NoPendingAmend);
        };
        self.confirmed_price = pending.price;
        self.confirmed_total_qty = pending.target_total_qty.max(self.cum_filled_qty);
        if self.confirmed_rem_qty() == 0 {
            self.status = ReservationStatus::Filled;
        }
        Ok(self)
    }

    /// FIX C.1.c: finalizes the order if the confirmed version had already filled completely.
    #[inline]
    pub fn with_modify_rejected(mut self) -> Result<Self, DenyReason> {
        if self.status != ReservationStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        if self.pending_amend.take().is_none() {
            return Err(DenyReason::NoPendingAmend);
        }
        if self.confirmed_rem_qty() == 0 {
            self.status = ReservationStatus::Filled;
        }
        Ok(self)
    }

    /// FIX C.1.c: keeps order active when `confirmed_rem_qty == 0` while `pending_rem_qty > 0`.
    #[inline]
    pub fn with_fill(
        mut self,
        fill_qty: QuantityRaw,
        size_increment: QuantityRaw,
    ) -> Result<Self, DenyReason> {
        if self.status != ReservationStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        let confirmed_rem = self.confirmed_rem_qty();
        if fill_qty == 0 || !fill_qty.is_multiple_of(size_increment) || fill_qty > confirmed_rem {
            return Err(DenyReason::InvalidFillQty);
        }
        self.cum_filled_qty += fill_qty;
        if self.confirmed_rem_qty() == 0 && self.pending_rem_qty() == 0 {
            self.pending_amend = None;
            self.status = ReservationStatus::Filled;
        }
        Ok(self)
    }

    #[inline]
    pub fn with_cancel(mut self) -> Result<Self, DenyReason> {
        if self.status != ReservationStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        self.pending_amend = None;
        self.status = ReservationStatus::Canceled;
        Ok(self)
    }
}
