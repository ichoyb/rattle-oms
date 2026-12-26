//! Single-write-path exposure and position ledger for [`super::RiskEngine`].
//!
//! Every order lifecycle transition (submit, modify, ack, reject, fill, cancel) updates
//! aggregate balances, pending directional quantities, and active/reduce-only counts
//! exclusively through [`RiskLedger::preview_transition`].

use super::order::OrderExposure;
use crate::types::{DenyReason, NotionalRaw, OrderSide, QuantityRaw};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct RiskLedger {
    pub net_position: i128,
    pub pending_buy_qty: u128,
    pub pending_sell_qty: u128,
    pub total_reserved_notional: NotionalRaw,
    pub active_orders: u32,
    pub active_reduce_only_buy: u32,
    pub active_reduce_only_sell: u32,
}

impl RiskLedger {
    pub const fn new() -> Self {
        Self {
            net_position: 0,
            pending_buy_qty: 0,
            pending_sell_qty: 0,
            total_reserved_notional: 0,
            active_orders: 0,
            active_reduce_only_buy: 0,
            active_reduce_only_sell: 0,
        }
    }

    #[inline]
    pub const fn pending_qty_for(&self, side: OrderSide) -> u128 {
        match side {
            OrderSide::Buy => self.pending_buy_qty,
            OrderSide::Sell => self.pending_sell_qty,
        }
    }

    #[inline]
    pub const fn has_active_reduce_only(&self, side: OrderSide) -> bool {
        match side {
            OrderSide::Buy => self.active_reduce_only_buy > 0,
            OrderSide::Sell => self.active_reduce_only_sell > 0,
        }
    }

    /// True iff `side` strictly opposes `net_position` and cumulative worst-case pending
    /// quantity on `side` cannot flip the position past zero.
    #[inline]
    pub const fn is_strictly_reducing(&self, side: OrderSide) -> bool {
        match side {
            OrderSide::Sell => {
                self.net_position > 0 && self.pending_sell_qty <= (self.net_position as u128)
            }
            OrderSide::Buy => {
                self.net_position < 0 && self.pending_buy_qty <= self.net_position.unsigned_abs()
            }
        }
    }

    /// True iff worst-case directional position on `side` stays within `max_position`.
    #[inline]
    pub const fn fits_worst_case_position(
        &self,
        side: OrderSide,
        max_position: QuantityRaw,
    ) -> bool {
        let max_pos = max_position as i128;
        let pending = self.pending_qty_for(side);
        if pending > (i128::MAX as u128) {
            return false;
        }
        let pending_i128 = pending as i128;
        match side {
            OrderSide::Buy => match self.net_position.checked_add(pending_i128) {
                Some(wc_long) => wc_long <= max_pos,
                None => false,
            },
            OrderSide::Sell => match pending_i128.checked_sub(self.net_position) {
                Some(wc_short) => wc_short <= max_pos,
                None => false,
            },
        }
    }

    /// Purely computes the candidate ledger after replacing `old` exposure with `new`
    /// exposure and applying `position_delta`. Fails without mutating on arithmetic overflow.
    #[inline]
    pub fn preview_transition(
        &self,
        old: OrderExposure,
        new: OrderExposure,
        position_delta: i128,
    ) -> Result<Self, DenyReason> {
        let mut next = *self;

        // 1. Remove old slot contribution (guaranteed <= current totals by ledger invariant).
        if old.active {
            next.active_orders -= 1;
            next.total_reserved_notional -= old.notional;
            match old.side {
                OrderSide::Buy => {
                    next.pending_buy_qty -= old.qty;
                    if old.reduce_only {
                        next.active_reduce_only_buy -= 1;
                    }
                }
                OrderSide::Sell => {
                    next.pending_sell_qty -= old.qty;
                    if old.reduce_only {
                        next.active_reduce_only_sell -= 1;
                    }
                }
            }
        }

        // 2. Apply position delta (from venue fill).
        if position_delta != 0 {
            next.net_position = next
                .net_position
                .checked_add(position_delta)
                .ok_or(DenyReason::ExceedsMaxPosition)?;
        }

        // 3. Add new slot contribution with checked arithmetic.
        if new.active {
            next.active_orders = next
                .active_orders
                .checked_add(1)
                .ok_or(DenyReason::ReservationTableFull)?;
            next.total_reserved_notional = next
                .total_reserved_notional
                .checked_add(new.notional)
                .ok_or(DenyReason::InsufficientFreeBalance)?;
            match new.side {
                OrderSide::Buy => {
                    next.pending_buy_qty = next
                        .pending_buy_qty
                        .checked_add(new.qty)
                        .ok_or(DenyReason::ExceedsMaxPosition)?;
                    if new.reduce_only {
                        next.active_reduce_only_buy += 1;
                    }
                }
                OrderSide::Sell => {
                    next.pending_sell_qty = next
                        .pending_sell_qty
                        .checked_add(new.qty)
                        .ok_or(DenyReason::ExceedsMaxPosition)?;
                    if new.reduce_only {
                        next.active_reduce_only_sell += 1;
                    }
                }
            }
        }

        Ok(next)
    }
}

impl Default for RiskLedger {
    fn default() -> Self {
        Self::new()
    }
}
