//! Exact time-sliced TWAP planner and lifecycle state machine aligned with
//! NautilusTrader `crates/trading/src/algorithm/twap.rs`.
//!
//! Uses an O(1) schedule representation (`regular_prefix_count`, `regular_qty`,
//! `final_regular_qty`, `extra_remainder_qty`) instead of per-order `Vec` allocation.

use crate::indexing::{slice_get, slice_get_mut};
use crate::types::{
    DenyReason, InstrumentSpec, MAX_SLICES, OrderSide, OrderType, QuantityRaw, ScheduleId,
    TimestampNs,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TwapOrderReq {
    pub side: OrderSide,
    pub total_qty: QuantityRaw,
    pub qty_precision: u8,
    pub order_type: OrderType,
    pub horizon_ns: u64,
    pub interval_ns: u64,
    pub now_ns: TimestampNs,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TwapPlan {
    regular_prefix_count: usize,
    regular_qty: QuantityRaw,
    final_regular_qty: QuantityRaw,
    extra_remainder_qty: Option<QuantityRaw>,
    interval_ns: u64,
    total_slices: usize,
    total_qty: QuantityRaw,
}

impl TwapPlan {
    pub fn new(inst: &InstrumentSpec, req: &TwapOrderReq) -> Result<Self, DenyReason> {
        inst.validate()?;

        if req.order_type != OrderType::Market {
            return Err(DenyReason::UnsupportedOrderType);
        }
        if req.horizon_ns == 0 || req.interval_ns == 0 || req.horizon_ns < req.interval_ns {
            return Err(DenyReason::InvalidScheduleParams);
        }
        if req.qty_precision > inst.size_precision {
            return Err(DenyReason::InvalidQuantityPrecision);
        }
        if req.total_qty == 0 {
            return Err(DenyReason::QuantityNotPositive);
        }
        let inc = inst.size_increment;
        if !req.total_qty.is_multiple_of(inc) {
            return Err(DenyReason::QuantityNotMultipleOfIncrement);
        }

        let num_intervals = req.horizon_ns / req.interval_ns;
        let units = req.total_qty / inc;
        let units_per_interval = units / num_intervals;
        let qty_per_interval = units_per_interval * inc;

        // NautilusTrader parity: if a regular slice would be below size_increment or min_qty,
        // submit the entire order immediately as a single slice.
        if qty_per_interval == 0 || inst.min_qty.is_some_and(|m| qty_per_interval < m) {
            if let Some(min_q) = inst.min_qty
                && req.total_qty < min_q
            {
                return Err(DenyReason::QuantityBelowMinimum);
            }
            if let Some(max_q) = inst.max_qty
                && req.total_qty > max_q
            {
                return Err(DenyReason::QuantityExceedsMaximum);
            }
            return Ok(Self {
                regular_prefix_count: 0,
                regular_qty: 0,
                final_regular_qty: req.total_qty,
                extra_remainder_qty: None,
                interval_ns: req.interval_ns,
                total_slices: 1,
                total_qty: req.total_qty,
            });
        }

        if num_intervals > MAX_SLICES as u64 {
            return Err(DenyReason::ExceedsMaxSlices);
        }

        let regular_total = qty_per_interval * num_intervals;
        let remainder = req.total_qty - regular_total;

        let (final_regular_qty, extra_remainder_qty, total_slices) =
            if remainder > 0 && inst.min_qty.is_some_and(|m| remainder < m) {
                (qty_per_interval + remainder, None, num_intervals as usize)
            } else if remainder > 0 {
                (
                    qty_per_interval,
                    Some(remainder),
                    (num_intervals as usize) + 1,
                )
            } else {
                (qty_per_interval, None, num_intervals as usize)
            };

        if total_slices > MAX_SLICES {
            return Err(DenyReason::ExceedsMaxSlices);
        }
        let final_offset = ((total_slices - 1) as u64)
            .checked_mul(req.interval_ns)
            .ok_or(DenyReason::TimestampOverflow)?;
        if req.now_ns.checked_add(final_offset).is_none() {
            return Err(DenyReason::TimestampOverflow);
        }
        if let Some(max_q) = inst.max_qty
            && (qty_per_interval > max_q
                || final_regular_qty > max_q
                || extra_remainder_qty.is_some_and(|r| r > max_q))
        {
            return Err(DenyReason::QuantityExceedsMaximum);
        }

        Ok(Self {
            regular_prefix_count: (num_intervals as usize) - 1,
            regular_qty: qty_per_interval,
            final_regular_qty,
            extra_remainder_qty,
            interval_ns: req.interval_ns,
            total_slices,
            total_qty: req.total_qty,
        })
    }

    #[inline]
    pub const fn regular_prefix_count(&self) -> usize {
        self.regular_prefix_count
    }

    #[inline]
    pub const fn regular_qty(&self) -> QuantityRaw {
        self.regular_qty
    }

    #[inline]
    pub const fn final_regular_qty(&self) -> QuantityRaw {
        self.final_regular_qty
    }

    #[inline]
    pub const fn extra_remainder_qty(&self) -> Option<QuantityRaw> {
        self.extra_remainder_qty
    }

    #[inline]
    pub const fn total_slices(&self) -> usize {
        self.total_slices
    }

    #[inline]
    pub const fn total_qty(&self) -> QuantityRaw {
        self.total_qty
    }

    #[inline]
    pub const fn interval_ns(&self) -> u64 {
        self.interval_ns
    }

    #[inline]
    pub const fn slice_at(&self, idx: usize) -> Option<QuantityRaw> {
        if idx >= self.total_slices {
            return None;
        }
        if idx < self.regular_prefix_count {
            Some(self.regular_qty)
        } else if idx == self.regular_prefix_count {
            Some(self.final_regular_qty)
        } else {
            self.extra_remainder_qty
        }
    }

    #[inline]
    pub const fn closed_form_sum(&self) -> u128 {
        (self.regular_prefix_count as u128) * (self.regular_qty as u128)
            + (self.final_regular_qty as u128)
            + match self.extra_remainder_qty {
                Some(r) => r as u128,
                None => 0,
            }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u8)]
pub enum ScheduleStatus {
    Empty = 0,
    Active = 1,
    Completed = 2,
    Canceled = 3,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TwapSlot {
    pub status: ScheduleStatus,
    pub side: OrderSide,
    pub plan: TwapPlan,
    pub dispatched_slices: usize,
    pub dispatched_qty: QuantityRaw,
    pub remaining_qty: QuantityRaw,
    pub next_trigger_ns: TimestampNs,
}

impl TwapSlot {
    const fn empty() -> Self {
        Self {
            status: ScheduleStatus::Empty,
            side: OrderSide::Buy,
            plan: TwapPlan {
                regular_prefix_count: 0,
                regular_qty: 0,
                final_regular_qty: 0,
                extra_remainder_qty: None,
                interval_ns: 0,
                total_slices: 0,
                total_qty: 0,
            },
            dispatched_slices: 0,
            dispatched_qty: 0,
            remaining_qty: 0,
            next_trigger_ns: 0,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TwapDispatch {
    pub schedule_id: ScheduleId,
    pub slice_index: usize,
    pub qty: QuantityRaw,
    pub is_final_primary: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TwapTickOutcome {
    Dispatched(TwapDispatch),
    NotDue,
    NoOp,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TwapEngine {
    slots: Vec<TwapSlot>,
    next_slot: ScheduleId,
    active_count: u32,
}

impl TwapEngine {
    pub fn new(max_schedules: usize) -> Result<Self, DenyReason> {
        if max_schedules == 0 || max_schedules >= u32::MAX as usize {
            return Err(DenyReason::InvalidConfig);
        }
        let mut slots = Vec::new();
        slots
            .try_reserve_exact(max_schedules)
            .map_err(|_| DenyReason::InvalidConfig)?;
        slots.resize(max_schedules, TwapSlot::empty());
        Ok(Self {
            slots,
            next_slot: 0,
            active_count: 0,
        })
    }

    #[inline]
    pub const fn next_slot(&self) -> ScheduleId {
        self.next_slot
    }

    #[inline]
    pub const fn active_count(&self) -> u32 {
        self.active_count
    }

    #[inline]
    pub fn slot(&self, id: ScheduleId) -> Option<&TwapSlot> {
        if id < self.next_slot {
            // SAFETY: `id < self.next_slot <= self.slots.len()`.
            Some(unsafe { slice_get(&self.slots, id as usize) })
        } else {
            None
        }
    }

    #[inline]
    pub fn allocated_slots(&self) -> &[TwapSlot] {
        &self.slots[..self.next_slot as usize]
    }

    /// Validates schedule and capacity before mutating; submits slice 0 immediately.
    pub fn submit_primary(
        &mut self,
        inst: &InstrumentSpec,
        req: &TwapOrderReq,
    ) -> Result<TwapDispatch, DenyReason> {
        let plan = TwapPlan::new(inst, req)?;
        if (self.next_slot as usize) >= self.slots.len() {
            return Err(DenyReason::ScheduleTableFull);
        }

        let first_qty = plan.slice_at(0).ok_or(DenyReason::InvalidScheduleParams)?;
        let is_final = plan.total_slices == 1;
        let id = self.next_slot;
        let remaining = plan.total_qty - first_qty;

        // SAFETY: Checked `(self.next_slot as usize) < self.slots.len()` above.
        let slot = unsafe { slice_get_mut(&mut self.slots, id as usize) };
        *slot = TwapSlot {
            status: if is_final {
                ScheduleStatus::Completed
            } else {
                ScheduleStatus::Active
            },
            side: req.side,
            plan,
            dispatched_slices: 1,
            dispatched_qty: first_qty,
            remaining_qty: remaining,
            next_trigger_ns: if is_final {
                req.now_ns
            } else {
                req.now_ns + req.interval_ns
            },
        };
        self.next_slot += 1;
        if !is_final {
            self.active_count += 1;
        }

        Ok(TwapDispatch {
            schedule_id: id,
            slice_index: 0,
            qty: first_qty,
            is_final_primary: is_final,
        })
    }

    /// Advances a schedule on a clock tick. Guaranteed to emit `NoOp` once terminal.
    pub fn on_tick(&mut self, id: ScheduleId, now_ns: TimestampNs) -> TwapTickOutcome {
        if id >= self.next_slot {
            return TwapTickOutcome::NoOp;
        }
        // SAFETY: `id < self.next_slot <= self.slots.len()`.
        let slot = unsafe { slice_get_mut(&mut self.slots, id as usize) };
        if slot.status != ScheduleStatus::Active {
            return TwapTickOutcome::NoOp;
        }
        if now_ns < slot.next_trigger_ns {
            return TwapTickOutcome::NotDue;
        }

        let slice_index = slot.dispatched_slices;
        let Some(qty) = slot.plan.slice_at(slice_index) else {
            slot.status = ScheduleStatus::Completed;
            self.active_count -= 1;
            return TwapTickOutcome::NoOp;
        };

        slot.dispatched_slices += 1;
        slot.dispatched_qty += qty;
        slot.remaining_qty -= qty;

        let is_final = slot.dispatched_slices == slot.plan.total_slices;
        if is_final {
            slot.status = ScheduleStatus::Completed;
            self.active_count -= 1;
        } else {
            // Checked advancement on the anchored schedule grid; `TwapPlan::new` proved
            // `start_ns + (total_slices - 1) * interval_ns <= u64::MAX`, so this never overflows.
            slot.next_trigger_ns = slot
                .next_trigger_ns
                .checked_add(slot.plan.interval_ns)
                .expect("validated TWAP schedule trigger cannot overflow");
        }

        TwapTickOutcome::Dispatched(TwapDispatch {
            schedule_id: id,
            slice_index,
            qty,
            is_final_primary: is_final,
        })
    }

    /// Cancels an active schedule, returning un-dispatched remaining quantity.
    pub fn cancel_primary(&mut self, id: ScheduleId) -> Result<QuantityRaw, DenyReason> {
        if id >= self.next_slot {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `id < self.next_slot <= self.slots.len()`.
        let slot = unsafe { slice_get_mut(&mut self.slots, id as usize) };
        if slot.status != ScheduleStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        slot.status = ScheduleStatus::Canceled;
        self.active_count -= 1;
        Ok(slot.remaining_qty)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn inst(inc: u64, min_q: Option<u64>, max_q: Option<u64>) -> InstrumentSpec {
        InstrumentSpec {
            price_precision: 2,
            size_precision: 0,
            size_increment: inc,
            allow_negative_price: false,
            min_qty: min_q,
            max_qty: max_q,
            min_notional: None,
            max_notional: None,
        }
    }

    #[test]
    fn even_schedule_and_exact_lifecycle() {
        let spec = inst(1, Some(1), Some(100));
        let mut eng = TwapEngine::new(16).unwrap();
        let req = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 60,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 60_000_000_000,
            interval_ns: 10_000_000_000,
            now_ns: 1_000,
        };
        let d0 = eng.submit_primary(&spec, &req).unwrap();
        assert_eq!(d0.qty, 10);
        assert!(!d0.is_final_primary);
        assert_eq!(eng.active_count(), 1);

        let mut total = d0.qty;
        let mut now = 1_000u64;
        for step in 1..6 {
            now += 10_000_000_000;
            match eng.on_tick(d0.schedule_id, now) {
                TwapTickOutcome::Dispatched(d) => {
                    assert_eq!(d.slice_index, step);
                    assert_eq!(d.qty, 10);
                    assert_eq!(d.is_final_primary, step == 5);
                    total += d.qty;
                }
                other => panic!("unexpected outcome: {other:?}"),
            }
        }
        assert_eq!(total, 60);
        assert_eq!(eng.active_count(), 0);
        assert_eq!(
            eng.on_tick(d0.schedule_id, now + 100_000_000_000),
            TwapTickOutcome::NoOp
        );
    }

    #[test]
    fn remainder_merges_when_below_min_else_extra_slice() {
        let spec_merge = inst(1, Some(2), Some(10));
        let req = TwapOrderReq {
            side: OrderSide::Sell,
            total_qty: 10,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 30,
            interval_ns: 10,
            now_ns: 0,
        };
        let p_merge = TwapPlan::new(&spec_merge, &req).unwrap();
        assert_eq!(p_merge.total_slices(), 3);
        assert_eq!(p_merge.slice_at(0), Some(3));
        assert_eq!(p_merge.slice_at(1), Some(3));
        assert_eq!(p_merge.slice_at(2), Some(4));
        assert_eq!(p_merge.closed_form_sum(), 10);

        let spec_extra = inst(1, Some(1), Some(10));
        let p_extra = TwapPlan::new(&spec_extra, &req).unwrap();
        assert_eq!(p_extra.total_slices(), 4);
        assert_eq!(p_extra.slice_at(3), Some(1));
        assert_eq!(p_extra.closed_form_sum(), 10);
    }

    #[test]
    fn submits_entire_order_when_per_interval_below_min_qty() {
        let spec = inst(1, Some(5), Some(100));
        let req = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 12,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 60,
            interval_ns: 10,
            now_ns: 0,
        };
        let plan = TwapPlan::new(&spec, &req).unwrap();
        assert_eq!(plan.total_slices(), 1);
        assert_eq!(plan.slice_at(0), Some(12));
    }

    #[test]
    fn cancel_prevents_ghost_slices() {
        let spec = inst(1, Some(1), Some(100));
        let mut eng = TwapEngine::new(8).unwrap();
        let req = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 50,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 50,
            interval_ns: 10,
            now_ns: 100,
        };
        let d0 = eng.submit_primary(&spec, &req).unwrap();
        assert_eq!(eng.cancel_primary(d0.schedule_id), Ok(40));
        assert_eq!(
            eng.cancel_primary(d0.schedule_id),
            Err(DenyReason::OrderAlreadyTerminal)
        );
        assert_eq!(eng.on_tick(d0.schedule_id, 1_000), TwapTickOutcome::NoOp);
        let slot = eng.slot(d0.schedule_id).unwrap();
        assert_eq!(slot.dispatched_qty + slot.remaining_qty, 50);
    }

    #[test]
    fn rejects_timestamp_headroom_overflow() {
        let spec = inst(1, Some(1), Some(100));
        let req = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 10,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 20,
            interval_ns: 10,
            now_ns: u64::MAX - 5,
        };
        assert_eq!(
            TwapPlan::new(&spec, &req),
            Err(DenyReason::TimestampOverflow)
        );

        let req_final_overflow = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 3,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 3,
            interval_ns: 1,
            now_ns: u64::MAX - 1,
        };
        assert_eq!(
            TwapPlan::new(&spec, &req_final_overflow),
            Err(DenyReason::TimestampOverflow)
        );

        // Single-shot immediate slice needs no future timer tick, so now_ns == u64::MAX is valid.
        let req_single_at_max = TwapOrderReq {
            side: OrderSide::Buy,
            total_qty: 1,
            qty_precision: 0,
            order_type: OrderType::Market,
            horizon_ns: 1,
            interval_ns: 1,
            now_ns: u64::MAX,
        };
        let plan = TwapPlan::new(&spec, &req_single_at_max).unwrap();
        assert_eq!(plan.total_slices(), 1);
    }
}
