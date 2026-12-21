//! Exact quantity-capped order slicing aligned with NautilusTrader `SPLIT`.
//!
//! Reference semantics: `crates/trading/src/algorithm/split.rs` in
//! `nautechsystems/nautilus_trader`.

use crate::indexing::slice_get_mut;
use crate::types::{
    DenyReason, InstrumentSpec, MAX_SLICES, OrderType, QuantityRaw, TimeInForce,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SplitOrderReq {
    pub total_qty: QuantityRaw,
    pub qty_precision: u8,
    pub order_type: OrderType,
    pub tif: TimeInForce,
    pub max_child_qty: Option<QuantityRaw>,
    pub display_qty: Option<QuantityRaw>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SplitPlan {
    total_qty: QuantityRaw,
    size_increment: QuantityRaw,
    min_raw: QuantityRaw,
    max_raw: QuantityRaw,
    /// Number of spawned child slices; validated invariant: `children < MAX_SLICES`.
    children: usize,
}

impl SplitPlan {
    pub fn new(inst: &InstrumentSpec, req: &SplitOrderReq) -> Result<Self, DenyReason> {
        inst.validate()?;

        let _ = req.order_type; // Both `OrderType::Market` and `OrderType::Limit` are supported.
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
        if let Some(min_q) = inst.min_qty
            && req.total_qty < min_q
        {
            return Err(DenyReason::QuantityBelowMinimum);
        }

        if req.max_child_qty == Some(0) {
            return Err(DenyReason::InvalidScheduleParams);
        }
        let cap = match (inst.max_qty, req.max_child_qty) {
            (Some(a), Some(b)) => a.min(b),
            (Some(a), None) => a,
            (None, Some(b)) => b,
            (None, None) => req.total_qty,
        };
        let max_units = cap / inc;
        if max_units == 0 {
            return Err(DenyReason::InvalidScheduleParams);
        }

        let units = req.total_qty / inc;
        let count = units.div_ceil(max_units);

        if count > 1 && req.tif == TimeInForce::Fok {
            return Err(DenyReason::FokCannotSplit);
        }
        if count > MAX_SLICES as u64 {
            return Err(DenyReason::ExceedsMaxSlices);
        }

        let lower_bound = inst
            .min_qty
            .unwrap_or(0)
            .max(req.display_qty.unwrap_or(0))
            .max(inc);
        let min_units = lower_bound.div_ceil(inc).max(1);

        let max_min_units = units / count;
        if min_units > max_min_units {
            return Err(DenyReason::CannotSatisfyMinQty);
        }

        let min_raw = min_units
            .checked_mul(inc)
            .ok_or(DenyReason::InvalidScheduleParams)?;
        let max_raw = max_units
            .checked_mul(inc)
            .ok_or(DenyReason::InvalidScheduleParams)?;

        Ok(Self {
            total_qty: req.total_qty,
            size_increment: inc,
            min_raw,
            max_raw,
            children: (count as usize) - 1,
        })
    }

    #[inline]
    pub const fn total_qty(&self) -> QuantityRaw {
        self.total_qty
    }

    #[inline]
    pub const fn size_increment(&self) -> QuantityRaw {
        self.size_increment
    }

    #[inline]
    pub const fn min_raw(&self) -> QuantityRaw {
        self.min_raw
    }

    #[inline]
    pub const fn max_raw(&self) -> QuantityRaw {
        self.max_raw
    }

    #[inline]
    pub const fn children(&self) -> usize {
        self.children
    }

    #[inline]
    pub const fn total_slices(&self) -> usize {
        self.children + 1
    }

    /// Emits all slice quantities into a caller-provided buffer (zero heap allocation).
    pub fn emit_slices(&self, out: &mut [QuantityRaw]) -> Result<usize, DenyReason> {
        let total_slices = self.total_slices();
        if out.len() < total_slices {
            return Err(DenyReason::OutputBufferTooSmall);
        }

        let mut remaining = self.total_qty;
        let mut idx = 0usize;
        let mut rem_after = self.children;
        while rem_after >= 1 {
            // `min_raw * rem_after < min_raw * total_slices <= total_qty <= u64::MAX`.
            let reserved = self.min_raw * (rem_after as u64);
            let slice = self.max_raw.min(remaining - reserved);
            // SAFETY: Loop runs `self.children` times with `idx < self.children < total_slices <= out.len()`.
            *unsafe { slice_get_mut(out, idx) } = slice;
            remaining -= slice;
            idx += 1;
            rem_after -= 1;
        }
        // SAFETY: `idx == self.children < total_slices <= out.len()`.
        *unsafe { slice_get_mut(out, idx) } = remaining;
        Ok(total_slices)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn base_inst() -> InstrumentSpec {
        InstrumentSpec {
            price_precision: 2,
            size_precision: 0,
            size_increment: 1,
            allow_negative_price: false,
            min_qty: Some(3),
            max_qty: Some(4),
            min_notional: None,
            max_notional: None,
        }
    }

    #[test]
    fn reduces_earlier_slices_to_preserve_final_minimum() {
        let inst = base_inst();
        let req = SplitOrderReq {
            total_qty: 10,
            qty_precision: 0,
            order_type: OrderType::Limit,
            tif: TimeInForce::Gtc,
            max_child_qty: None,
            display_qty: None,
        };
        let plan = SplitPlan::new(&inst, &req).unwrap();
        assert_eq!(plan.total_slices(), 3);
        let mut buf = [999u64; 5];
        let written = plan.emit_slices(&mut buf).unwrap();
        assert_eq!(written, 3);
        assert_eq!(&buf[..3], &[4, 3, 3]);
        assert_eq!(&buf[3..], &[999, 999]);
    }

    #[test]
    fn denies_fok_when_multi_slice_and_allows_single_slice_fok() {
        let inst = base_inst();
        let multi = SplitOrderReq {
            total_qty: 8,
            qty_precision: 0,
            order_type: OrderType::Limit,
            tif: TimeInForce::Fok,
            max_child_qty: None,
            display_qty: None,
        };
        assert_eq!(
            SplitPlan::new(&inst, &multi),
            Err(DenyReason::FokCannotSplit)
        );

        let single = SplitOrderReq {
            total_qty: 4,
            ..multi
        };
        let plan = SplitPlan::new(&inst, &single).unwrap();
        assert_eq!(plan.total_slices(), 1);
    }

    #[test]
    fn denies_above_4096_slices() {
        let inst = InstrumentSpec {
            price_precision: 2,
            size_precision: 0,
            size_increment: 1,
            allow_negative_price: false,
            min_qty: Some(1),
            max_qty: Some(1),
            min_notional: None,
            max_notional: None,
        };
        let ok_req = SplitOrderReq {
            total_qty: 4_096,
            qty_precision: 0,
            order_type: OrderType::Market,
            tif: TimeInForce::Ioc,
            max_child_qty: None,
            display_qty: None,
        };
        assert_eq!(
            SplitPlan::new(&inst, &ok_req).unwrap().total_slices(),
            4_096
        );

        let too_many = SplitOrderReq {
            total_qty: 4_097,
            ..ok_req
        };
        assert_eq!(
            SplitPlan::new(&inst, &too_many),
            Err(DenyReason::ExceedsMaxSlices)
        );
    }

    #[test]
    fn randomized_conservation_and_bounds_property() {
        let mut seed: u64 = 0xCAFE_BABE_DEAD_BEEF;
        let mut next = || {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            seed
        };

        let mut out = vec![0u64; MAX_SLICES];
        let mut ok_count = 0usize;
        for _ in 0..5_000 {
            let inc = (next() % 10) + 1;
            let min_u = (next() % 5) + 1;
            let max_u = min_u + (next() % 20);
            let total_u = (next() % 300) + 1;

            let inst = InstrumentSpec {
                price_precision: 2,
                size_precision: 2,
                size_increment: inc,
                allow_negative_price: false,
                min_qty: Some(min_u * inc),
                max_qty: Some(max_u * inc),
                min_notional: None,
                max_notional: None,
            };
            let req = SplitOrderReq {
                total_qty: total_u * inc,
                qty_precision: 2,
                order_type: OrderType::Limit,
                tif: TimeInForce::Gtc,
                max_child_qty: None,
                display_qty: None,
            };
            if let Ok(plan) = SplitPlan::new(&inst, &req) {
                ok_count += 1;
                let n = plan.emit_slices(&mut out).unwrap();
                assert!((1..=MAX_SLICES).contains(&n));
                let mut sum: u128 = 0;
                for &s in &out[..n] {
                    assert!(s >= plan.min_raw() && s <= plan.max_raw());
                    assert_eq!(s % inc, 0);
                    sum += s as u128;
                }
                assert_eq!(sum, req.total_qty as u128);
            }
        }
        assert!(ok_count > 1_000);
    }
}
