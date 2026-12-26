//! Unified pre-trade admission checks with frozen, deterministic rejection priority
//! shared identically across `submit_order` and `modify_order`.
//!
//! Priority order (documented in `spec/SPECIFICATION.md` §2.4):
//! 1. `TradingHalted`
//! 2. Slot state (`OrderNotFound` -> `OrderAlreadyTerminal` -> `AmendAlreadyPending`)
//! 3. Structural price & quantity checks (`InvalidPricePrecision` -> `PriceNotPositive` ->
//!    `InvalidQuantityPrecision` -> `QuantityNotPositive` -> `QuantityNotMultipleOfIncrement` ->
//!    `QuantityExceedsMaximum` -> `QuantityBelowMinimum`)
//! 4. `TradingReducingOnly` -> `ReduceOnlyWouldIncreasePosition`
//! 5. Total-order notional bounds (`NotionalExceedsMaxPerOrder` ->
//!    `NotionalExceedsInstrumentMax` -> `NotionalBelowMinimum` unless `reduce_only`)
//! 6. Worst-case directional position cap (`ExceedsMaxPosition`)
//! 7. Free balance reservation (`InsufficientFreeBalance`)
//! 8. Capacity & rate limit (`ReservationTableFull`, `RateLimitExceeded`)

use super::RiskConfig;
use super::ledger::RiskLedger;
use crate::types::{
    DenyReason, InstrumentSpec, NotionalRaw, OrderSide, PriceRaw, QuantityRaw, TradingState,
    calc_notional,
};

#[inline]
pub fn check_price(
    inst: &InstrumentSpec,
    price: PriceRaw,
    precision: u8,
) -> Result<(), DenyReason> {
    if precision > inst.price_precision {
        return Err(DenyReason::InvalidPricePrecision);
    }
    if !inst.allow_negative_price && price <= 0 {
        return Err(DenyReason::PriceNotPositive);
    }
    Ok(())
}

#[inline]
pub fn check_qty(inst: &InstrumentSpec, qty: QuantityRaw, precision: u8) -> Result<(), DenyReason> {
    if precision > inst.size_precision {
        return Err(DenyReason::InvalidQuantityPrecision);
    }
    if qty == 0 {
        return Err(DenyReason::QuantityNotPositive);
    }
    if !qty.is_multiple_of(inst.size_increment) {
        return Err(DenyReason::QuantityNotMultipleOfIncrement);
    }
    if let Some(max_q) = inst.max_qty
        && qty > max_q
    {
        return Err(DenyReason::QuantityExceedsMaximum);
    }
    if let Some(min_q) = inst.min_qty
        && qty < min_q
    {
        return Err(DenyReason::QuantityBelowMinimum);
    }
    Ok(())
}

#[inline]
pub fn check_notional(
    config: &RiskConfig,
    notional: NotionalRaw,
    reduce_only: bool,
) -> Result<(), DenyReason> {
    if let Some(max_per_order) = config.max_notional_per_order
        && notional > max_per_order
    {
        return Err(DenyReason::NotionalExceedsMaxPerOrder);
    }
    if let Some(max_inst) = config.instrument.max_notional
        && notional > max_inst
    {
        return Err(DenyReason::NotionalExceedsInstrumentMax);
    }
    if !reduce_only
        && let Some(min_inst) = config.instrument.min_notional
        && notional < min_inst
    {
        return Err(DenyReason::NotionalBelowMinimum);
    }
    Ok(())
}

/// Bundled order attributes checked during admission steps 4–7.
#[derive(Clone, Copy, Debug)]
pub struct AdmissionTarget {
    pub side: OrderSide,
    pub price: PriceRaw,
    pub total_qty: QuantityRaw,
    pub reduce_only: bool,
}

/// Validates steps 4–7 uniformly for both `submit_order` and `modify_order`.
#[inline]
pub fn validate_candidate_risk(
    config: &RiskConfig,
    trading_state: TradingState,
    current_ledger: &RiskLedger,
    candidate_ledger: &RiskLedger,
    target: AdmissionTarget,
) -> Result<(), DenyReason> {
    // 4. Reducing-state and reduce_only headroom enforcement.
    let is_reducing = candidate_ledger.is_strictly_reducing(target.side);
    if trading_state == TradingState::Reducing && !is_reducing {
        return Err(DenyReason::TradingReducingOnly);
    }
    if (target.reduce_only || current_ledger.has_active_reduce_only(target.side)) && !is_reducing {
        return Err(DenyReason::ReduceOnlyWouldIncreasePosition);
    }

    // 5. Total-order notional bounds (matching NautilusTrader `check_order_limits`).
    let total_notional = calc_notional(target.price, target.total_qty);
    check_notional(config, total_notional, target.reduce_only)?;

    // 6. Worst-case directional position cap.
    if !candidate_ledger.fits_worst_case_position(target.side, config.max_position) {
        return Err(DenyReason::ExceedsMaxPosition);
    }

    // 7. Free balance reservation cap.
    if candidate_ledger.total_reserved_notional > config.balance {
        return Err(DenyReason::InsufficientFreeBalance);
    }

    Ok(())
}
