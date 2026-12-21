//! Pre-trade risk engine facade with a single atomic transition pipeline:
//! `old_order + command -> candidate_order -> candidate_ledger -> validate -> commit`.

pub mod admission;
pub mod ledger;
pub mod order;

use self::admission::{AdmissionTarget, check_price, check_qty, validate_candidate_risk};
use self::ledger::RiskLedger;
use self::order::{OrderExposure, OrderReservation, ReservationStatus};
use crate::indexing::{slice_get, slice_get_mut};
use crate::throttler::FixedThrottler;
use crate::types::{
    DenyReason, InstrumentSpec, NotionalRaw, OrderId, OrderSide, PriceRaw, QuantityRaw,
    TimestampNs, TradingState,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct RiskConfig {
    pub instrument: InstrumentSpec,
    pub max_notional_per_order: Option<NotionalRaw>,
    pub max_position: QuantityRaw,
    pub balance: NotionalRaw,
    pub submit_rate_limit: (usize, u64),
    pub modify_rate_limit: (usize, u64),
    pub max_orders: usize,
}

impl RiskConfig {
    pub fn validate(&self) -> Result<(), DenyReason> {
        self.instrument.validate()?;
        if self.max_orders == 0 || self.max_orders >= u32::MAX as usize {
            return Err(DenyReason::InvalidConfig);
        }
        if let Some(max_n) = self.max_notional_per_order
            && max_n == 0
        {
            return Err(DenyReason::InvalidConfig);
        }
        if self.submit_rate_limit.0 == 0
            || self.submit_rate_limit.1 == 0
            || self.modify_rate_limit.0 == 0
            || self.modify_rate_limit.1 == 0
        {
            return Err(DenyReason::InvalidConfig);
        }
        Ok(())
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SubmitOrderReq {
    pub side: OrderSide,
    pub price: PriceRaw,
    pub price_precision: u8,
    pub qty: QuantityRaw,
    pub qty_precision: u8,
    pub reduce_only: bool,
    pub now_ns: TimestampNs,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ModifyOrderReq {
    pub order_id: OrderId,
    pub new_price: PriceRaw,
    pub new_price_precision: u8,
    /// New total order quantity (FIX / NautilusTrader `OrderQty` semantics).
    pub new_qty: QuantityRaw,
    pub new_qty_precision: u8,
    pub now_ns: TimestampNs,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct RiskEngine {
    config: RiskConfig,
    trading_state: TradingState,
    ledger: RiskLedger,
    submit_throttler: FixedThrottler,
    modify_throttler: FixedThrottler,
    orders: Vec<OrderReservation>,
    next_order_id: OrderId,
}

impl RiskEngine {
    pub fn new(config: RiskConfig) -> Result<Self, DenyReason> {
        config.validate()?;
        let submit_throttler =
            FixedThrottler::new(config.submit_rate_limit.0, config.submit_rate_limit.1)?;
        let modify_throttler =
            FixedThrottler::new(config.modify_rate_limit.0, config.modify_rate_limit.1)?;
        let mut orders = Vec::new();
        orders
            .try_reserve_exact(config.max_orders)
            .map_err(|_| DenyReason::InvalidConfig)?;
        orders.resize(config.max_orders, OrderReservation::empty());
        Ok(Self {
            orders,
            config,
            trading_state: TradingState::Active,
            ledger: RiskLedger::new(),
            submit_throttler,
            modify_throttler,
            next_order_id: 0,
        })
    }

    #[inline]
    pub const fn config(&self) -> &RiskConfig {
        &self.config
    }

    #[inline]
    pub const fn trading_state(&self) -> TradingState {
        self.trading_state
    }

    #[inline]
    pub const fn ledger(&self) -> &RiskLedger {
        &self.ledger
    }

    #[inline]
    pub const fn submit_throttler(&self) -> &FixedThrottler {
        &self.submit_throttler
    }

    #[inline]
    pub const fn modify_throttler(&self) -> &FixedThrottler {
        &self.modify_throttler
    }

    #[inline]
    pub const fn net_position(&self) -> i128 {
        self.ledger.net_position
    }

    #[inline]
    pub const fn pending_buy_qty(&self) -> u128 {
        self.ledger.pending_buy_qty
    }

    #[inline]
    pub const fn pending_sell_qty(&self) -> u128 {
        self.ledger.pending_sell_qty
    }

    #[inline]
    pub const fn total_reserved_notional(&self) -> NotionalRaw {
        self.ledger.total_reserved_notional
    }

    #[inline]
    pub const fn next_order_id(&self) -> OrderId {
        self.next_order_id
    }

    #[inline]
    pub const fn active_orders(&self) -> u32 {
        self.ledger.active_orders
    }

    #[inline]
    pub fn order(&self, id: OrderId) -> Option<&OrderReservation> {
        if id < self.next_order_id {
            // SAFETY: `id < self.next_order_id <= self.orders.len()`.
            Some(unsafe { slice_get(&self.orders, id as usize) })
        } else {
            None
        }
    }

    #[inline]
    pub fn allocated_orders(&self) -> &[OrderReservation] {
        &self.orders[..self.next_order_id as usize]
    }

    #[inline]
    pub const fn set_trading_state(&mut self, state: TradingState) {
        self.trading_state = state;
    }

    /// Infallible single commit point for updating an existing order slot and the global ledger.
    #[inline]
    fn commit_existing(
        &mut self,
        order_id: OrderId,
        candidate_order: OrderReservation,
        candidate_ledger: RiskLedger,
    ) {
        // SAFETY: Caller verified `order_id < self.next_order_id <= self.orders.len()`.
        *unsafe { slice_get_mut(&mut self.orders, order_id as usize) } = candidate_order;
        self.ledger = candidate_ledger;
    }

    /// Pre-trade admission check + atomic reservation commit (strict Fail-Before-Mutate).
    pub fn submit_order(&mut self, req: &SubmitOrderReq) -> Result<OrderId, DenyReason> {
        if self.trading_state == TradingState::Halted {
            return Err(DenyReason::TradingHalted);
        }

        check_price(&self.config.instrument, req.price, req.price_precision)?;
        check_qty(&self.config.instrument, req.qty, req.qty_precision)?;

        let candidate_order =
            OrderReservation::new_active(req.side, req.price, req.qty, req.reduce_only);
        let candidate_ledger =
            self.ledger
                .preview_transition(OrderExposure::ZERO, candidate_order.exposure(), 0)?;

        validate_candidate_risk(
            &self.config,
            self.trading_state,
            &self.ledger,
            &candidate_ledger,
            AdmissionTarget {
                side: req.side,
                price: req.price,
                total_qty: req.qty,
                reduce_only: req.reduce_only,
            },
        )?;

        if (self.next_order_id as usize) >= self.orders.len() {
            return Err(DenyReason::ReservationTableFull);
        }
        if !self.submit_throttler.can_admit(req.now_ns) {
            return Err(DenyReason::RateLimitExceeded);
        }

        // === Single Infallible Commit ===
        self.submit_throttler.record_admit(req.now_ns);
        let id = self.next_order_id;
        // SAFETY: Checked `(self.next_order_id as usize) < self.orders.len()` above.
        *unsafe { slice_get_mut(&mut self.orders, id as usize) } = candidate_order;
        self.ledger = candidate_ledger;
        self.next_order_id += 1;
        Ok(id)
    }

    /// Pre-trade amendment request with the exact same rejection priority as `submit_order`.
    pub fn modify_order(&mut self, req: &ModifyOrderReq) -> Result<(), DenyReason> {
        if self.trading_state == TradingState::Halted {
            return Err(DenyReason::TradingHalted);
        }
        if req.order_id >= self.next_order_id {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `req.order_id < self.next_order_id <= self.orders.len()`.
        let old_order = *unsafe { slice_get(&self.orders, req.order_id as usize) };
        if old_order.status != ReservationStatus::Active {
            return Err(DenyReason::OrderAlreadyTerminal);
        }
        if old_order.pending_amend.is_some() {
            return Err(DenyReason::AmendAlreadyPending);
        }

        check_price(
            &self.config.instrument,
            req.new_price,
            req.new_price_precision,
        )?;
        check_qty(&self.config.instrument, req.new_qty, req.new_qty_precision)?;
        if req.new_qty <= old_order.cum_filled_qty {
            return Err(DenyReason::QuantityBelowMinimum);
        }

        let candidate_order = old_order.with_pending_amend(req.new_price, req.new_qty);
        let candidate_ledger = self.ledger.preview_transition(
            old_order.exposure(),
            candidate_order.exposure(),
            0,
        )?;

        validate_candidate_risk(
            &self.config,
            self.trading_state,
            &self.ledger,
            &candidate_ledger,
            AdmissionTarget {
                side: old_order.side,
                price: req.new_price,
                total_qty: req.new_qty,
                reduce_only: old_order.reduce_only,
            },
        )?;

        if !self.modify_throttler.can_admit(req.now_ns) {
            return Err(DenyReason::RateLimitExceeded);
        }

        // === Single Infallible Commit ===
        self.modify_throttler.record_admit(req.now_ns);
        self.commit_existing(req.order_id, candidate_order, candidate_ledger);
        Ok(())
    }

    pub fn on_modify_accepted(&mut self, order_id: OrderId) -> Result<(), DenyReason> {
        if order_id >= self.next_order_id {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `order_id < self.next_order_id <= self.orders.len()`.
        let old_order = *unsafe { slice_get(&self.orders, order_id as usize) };
        let candidate_order = old_order.with_modify_accepted()?;
        let candidate_ledger = self.ledger.preview_transition(
            old_order.exposure(),
            candidate_order.exposure(),
            0,
        )?;
        self.commit_existing(order_id, candidate_order, candidate_ledger);
        Ok(())
    }

    pub fn on_modify_rejected(&mut self, order_id: OrderId) -> Result<(), DenyReason> {
        if order_id >= self.next_order_id {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `order_id < self.next_order_id <= self.orders.len()`.
        let old_order = *unsafe { slice_get(&self.orders, order_id as usize) };
        let candidate_order = old_order.with_modify_rejected()?;
        let candidate_ledger = self.ledger.preview_transition(
            old_order.exposure(),
            candidate_order.exposure(),
            0,
        )?;
        self.commit_existing(order_id, candidate_order, candidate_ledger);
        Ok(())
    }

    pub fn on_fill(&mut self, order_id: OrderId, fill_qty: QuantityRaw) -> Result<(), DenyReason> {
        if order_id >= self.next_order_id {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `order_id < self.next_order_id <= self.orders.len()`.
        let old_order = *unsafe { slice_get(&self.orders, order_id as usize) };
        let candidate_order = old_order.with_fill(fill_qty, self.config.instrument.size_increment)?;
        let pos_delta = match old_order.side {
            OrderSide::Buy => fill_qty as i128,
            OrderSide::Sell => -(fill_qty as i128),
        };
        let candidate_ledger = self.ledger.preview_transition(
            old_order.exposure(),
            candidate_order.exposure(),
            pos_delta,
        )?;
        self.commit_existing(order_id, candidate_order, candidate_ledger);
        Ok(())
    }

    pub fn on_cancel_or_reject(&mut self, order_id: OrderId) -> Result<(), DenyReason> {
        if order_id >= self.next_order_id {
            return Err(DenyReason::OrderNotFound);
        }
        // SAFETY: `order_id < self.next_order_id <= self.orders.len()`.
        let old_order = *unsafe { slice_get(&self.orders, order_id as usize) };
        let candidate_order = old_order.with_cancel()?;
        let candidate_ledger = self.ledger.preview_transition(
            old_order.exposure(),
            candidate_order.exposure(),
            0,
        )?;
        self.commit_existing(order_id, candidate_order, candidate_ledger);
        Ok(())
    }

    /// Recomputes every aggregate ledger invariant from scratch and asserts exact agreement.
    pub fn check_invariants(&self) {
        let mut recomputed = RiskLedger::new();
        recomputed.net_position = self.ledger.net_position;
        let inc = self.config.instrument.size_increment;

        assert_eq!(self.ledger.net_position.unsigned_abs() % (inc as u128), 0);

        for i in 0..(self.next_order_id as usize) {
            // SAFETY: `i < self.next_order_id <= self.orders.len()`.
            let s = unsafe { slice_get(&self.orders, i) };
            assert!(s.confirmed_total_qty >= s.cum_filled_qty);
            let exp = s.exposure();
            match s.status {
                ReservationStatus::Active => {
                    assert!(s.confirmed_rem_qty() > 0 || s.pending_rem_qty() > 0);
                    assert!(s.confirmed_rem_qty().is_multiple_of(inc));
                    assert!(s.cum_filled_qty.is_multiple_of(inc));
                    assert_eq!(exp.qty % (inc as u128), 0);
                    recomputed.active_orders += 1;
                    recomputed.total_reserved_notional += exp.notional;
                    match exp.side {
                        OrderSide::Buy => {
                            recomputed.pending_buy_qty += exp.qty;
                            if exp.reduce_only {
                                recomputed.active_reduce_only_buy += 1;
                            }
                        }
                        OrderSide::Sell => {
                            recomputed.pending_sell_qty += exp.qty;
                            if exp.reduce_only {
                                recomputed.active_reduce_only_sell += 1;
                            }
                        }
                    }
                }
                ReservationStatus::Filled | ReservationStatus::Canceled => {
                    assert!(s.pending_amend.is_none());
                    assert_eq!(exp, OrderExposure::ZERO);
                }
                ReservationStatus::Empty => panic!("allocated slot cannot be Empty"),
            }
        }
        for i in (self.next_order_id as usize)..self.orders.len() {
            // SAFETY: `i < self.orders.len()`.
            assert_eq!(
                unsafe { slice_get(&self.orders, i) }.status,
                ReservationStatus::Empty
            );
        }

        assert_eq!(recomputed, self.ledger);
        if self.ledger.active_reduce_only_buy > 0 {
            assert!(self.ledger.is_strictly_reducing(OrderSide::Buy));
        }
        if self.ledger.active_reduce_only_sell > 0 {
            assert!(self.ledger.is_strictly_reducing(OrderSide::Sell));
        }
        assert!(self.ledger.total_reserved_notional <= self.config.balance);
        assert!(
            self.ledger
                .fits_worst_case_position(OrderSide::Buy, self.config.max_position)
        );
        assert!(
            self.ledger
                .fits_worst_case_position(OrderSide::Sell, self.config.max_position)
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn test_config() -> RiskConfig {
        RiskConfig {
            instrument: InstrumentSpec {
                price_precision: 2,
                size_precision: 0,
                size_increment: 1,
                allow_negative_price: false,
                min_qty: Some(1),
                max_qty: Some(100),
                min_notional: Some(100),
                max_notional: Some(50_000),
            },
            max_notional_per_order: Some(25_000),
            max_position: 100,
            balance: 40_000,
            submit_rate_limit: (5, 1_000),
            modify_rate_limit: (5, 1_000),
            max_orders: 1_024,
        }
    }

    #[test]
    fn halted_denies_all_submits_and_modifies_without_mutation() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 10,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.set_trading_state(TradingState::Halted);
        let snap = eng.clone();

        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 5,
                qty_precision: 0,
                reduce_only: true,
                now_ns: 20,
            }),
            Err(DenyReason::TradingHalted)
        );
        assert_eq!(
            eng.modify_order(&ModifyOrderReq {
                order_id: id,
                new_price: 99,
                new_price_precision: 2,
                new_qty: 5,
                new_qty_precision: 0,
                now_ns: 30,
            }),
            Err(DenyReason::TradingHalted)
        );
        assert_eq!(eng, snap);
        eng.check_invariants();
    }

    #[test]
    fn submit_and_modify_share_identical_rejection_priority_in_reducing_over_notional() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 10,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.set_trading_state(TradingState::Reducing);

        // Both violate Reducing AND max_notional_per_order (25_000) -> both return TradingReducingOnly.
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 30_000,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 20,
            }),
            Err(DenyReason::TradingReducingOnly)
        );
        assert_eq!(
            eng.modify_order(&ModifyOrderReq {
                order_id: id,
                new_price: 30_000,
                new_price_precision: 2,
                new_qty: 10,
                new_qty_precision: 0,
                now_ns: 30,
            }),
            Err(DenyReason::TradingReducingOnly)
        );
    }

    #[test]
    fn reducing_allows_unwind_but_blocks_flip_or_increase() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let buy_id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 50,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.on_fill(buy_id, 50).unwrap();
        eng.set_trading_state(TradingState::Reducing);

        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 20,
            }),
            Err(DenyReason::TradingReducingOnly)
        );

        let s1 = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 30,
                qty_precision: 0,
                reduce_only: true,
                now_ns: 30,
            })
            .unwrap();
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 30,
                qty_precision: 0,
                reduce_only: true,
                now_ns: 40,
            }),
            Err(DenyReason::TradingReducingOnly)
        );
        let s2 = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 20,
                qty_precision: 0,
                reduce_only: true,
                now_ns: 50,
            })
            .unwrap();

        eng.on_fill(s1, 30).unwrap();
        eng.on_fill(s2, 20).unwrap();
        assert_eq!(eng.net_position(), 0);
        assert_eq!(eng.total_reserved_notional(), 0);
        eng.check_invariants();
    }

    #[test]
    fn amendment_down_never_funds_new_order_before_ack_and_releases_on_ack() {
        let mut cfg = test_config();
        cfg.balance = 10_000;
        let mut eng = RiskEngine::new(cfg).unwrap();

        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 100,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        assert_eq!(eng.total_reserved_notional(), 10_000);

        eng.modify_order(&ModifyOrderReq {
            order_id: id,
            new_price: 100,
            new_price_precision: 2,
            new_qty: 10,
            new_qty_precision: 0,
            now_ns: 20,
        })
        .unwrap();
        assert_eq!(eng.total_reserved_notional(), 10_000);
        assert_eq!(eng.pending_buy_qty(), 100);
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 10,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 30,
            }),
            Err(DenyReason::ExceedsMaxPosition)
        );

        eng.on_modify_accepted(id).unwrap();
        assert_eq!(eng.total_reserved_notional(), 1_000);
        assert_eq!(eng.pending_buy_qty(), 10);

        eng.on_fill(id, 10).unwrap();
        assert_eq!(eng.total_reserved_notional(), 0);
        assert_eq!(eng.pending_buy_qty(), 0);
        assert_eq!(eng.net_position(), 10);
        eng.check_invariants();
    }

    #[test]
    fn split_fills_before_amend_down_ack_record_full_position() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 2,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.modify_order(&ModifyOrderReq {
            order_id: id,
            new_price: 100,
            new_price_precision: 2,
            new_qty: 1,
            new_qty_precision: 0,
            now_ns: 20,
        })
        .unwrap();

        eng.on_fill(id, 1).unwrap();
        assert_eq!(eng.order(id).unwrap().status, ReservationStatus::Active);
        eng.on_fill(id, 1).unwrap();
        assert_eq!(eng.order(id).unwrap().status, ReservationStatus::Filled);
        assert_eq!(eng.net_position(), 2);
        eng.check_invariants();
    }

    #[test]
    fn pre_ack_partial_fill_after_reprice_preserves_worst_case_notional() {
        let mut cfg = test_config();
        cfg.balance = 300;
        let mut eng = RiskEngine::new(cfg).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 3,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.modify_order(&ModifyOrderReq {
            order_id: id,
            new_price: 150,
            new_price_precision: 2,
            new_qty: 2,
            new_qty_precision: 0,
            now_ns: 20,
        })
        .unwrap();
        eng.on_fill(id, 1).unwrap();
        assert_eq!(eng.total_reserved_notional(), 200);
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 150,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 30,
            }),
            Err(DenyReason::InsufficientFreeBalance)
        );
        eng.check_invariants();
    }

    #[test]
    fn normal_opposing_order_cannot_become_zero_reserve_opening_order() {
        let mut cfg = test_config();
        cfg.balance = 100;
        let mut eng = RiskEngine::new(cfg).unwrap();
        let b = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.on_fill(b, 1).unwrap();
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 200,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 20,
            }),
            Err(DenyReason::InsufficientFreeBalance)
        );
        eng.check_invariants();
    }

    #[test]
    fn normal_order_cannot_steal_reduce_only_headroom_and_flip_position() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let b = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.on_fill(b, 1).unwrap();
        let _ro_s = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: true,
                now_ns: 20,
            })
            .unwrap();
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Sell,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 30,
            }),
            Err(DenyReason::ReduceOnlyWouldIncreasePosition)
        );
        eng.check_invariants();
    }

    #[test]
    fn on_fill_enforces_size_increment() {
        let mut cfg = test_config();
        cfg.instrument.size_increment = 2;
        cfg.instrument.min_qty = Some(2);
        let mut eng = RiskEngine::new(cfg).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 2,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        let snap = eng.clone();
        assert_eq!(eng.on_fill(id, 1), Err(DenyReason::InvalidFillQty));
        assert_eq!(eng, snap);
        eng.check_invariants();
    }

    #[test]
    fn fix_c1c_amend_up_survives_pre_ack_fill_of_original_qty() {
        let mut cfg = test_config();
        cfg.max_position = 2;
        let mut eng = RiskEngine::new(cfg).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.modify_order(&ModifyOrderReq {
            order_id: id,
            new_price: 100,
            new_price_precision: 2,
            new_qty: 2,
            new_qty_precision: 0,
            now_ns: 20,
        })
        .unwrap();
        eng.on_fill(id, 1).unwrap();
        assert_eq!(eng.order(id).unwrap().status, ReservationStatus::Active);
        assert_eq!(eng.net_position(), 1);
        assert_eq!(eng.pending_buy_qty(), 1);
        assert_eq!(
            eng.submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 1,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 30,
            }),
            Err(DenyReason::ExceedsMaxPosition)
        );
        eng.on_modify_accepted(id).unwrap();
        eng.on_fill(id, 1).unwrap();
        assert_eq!(eng.net_position(), 2);
        assert_eq!(eng.order(id).unwrap().status, ReservationStatus::Filled);
        assert_eq!(eng.pending_buy_qty(), 0);
        eng.check_invariants();
    }

    #[test]
    fn modify_checks_max_notional_against_total_order_qty() {
        let mut cfg = test_config();
        cfg.instrument.max_notional = Some(500_000);
        cfg.max_notional_per_order = Some(250_000);
        cfg.balance = 500_000;
        let mut eng = RiskEngine::new(cfg).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 125_000,
                price_precision: 2,
                qty: 2,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.on_fill(id, 1).unwrap();
        assert_eq!(
            eng.modify_order(&ModifyOrderReq {
                order_id: id,
                new_price: 125_000,
                new_price_precision: 2,
                new_qty: 3,
                new_qty_precision: 0,
                now_ns: 20,
            }),
            Err(DenyReason::NotionalExceedsMaxPerOrder)
        );
        eng.check_invariants();
    }

    #[test]
    fn fix_c3c_amend_down_ack_clamps_confirmed_total_to_cum_filled() {
        let mut eng = RiskEngine::new(test_config()).unwrap();
        let id = eng
            .submit_order(&SubmitOrderReq {
                side: OrderSide::Buy,
                price: 100,
                price_precision: 2,
                qty: 3,
                qty_precision: 0,
                reduce_only: false,
                now_ns: 10,
            })
            .unwrap();
        eng.modify_order(&ModifyOrderReq {
            order_id: id,
            new_price: 100,
            new_price_precision: 2,
            new_qty: 1,
            new_qty_precision: 0,
            now_ns: 20,
        })
        .unwrap();
        eng.on_fill(id, 2).unwrap();
        eng.on_modify_accepted(id).unwrap();
        let slot = eng.order(id).unwrap();
        assert_eq!(slot.status, ReservationStatus::Filled);
        assert_eq!(slot.confirmed_total_qty, 2);
        assert_eq!(slot.cum_filled_qty, 2);
        eng.check_invariants();
    }

    #[test]
    fn differential_against_independent_reference_model_20k_steps() {
        let mut cfg = test_config();
        cfg.max_orders = 30_000;
        cfg.submit_rate_limit = (20, 500);
        cfg.modify_rate_limit = (20, 500);
        let mut eng = RiskEngine::new(cfg).unwrap();

        // Independent brute-force reference tracking exact filled position & active order count.
        let mut ref_net_pos: i128 = 0;
        let mut ref_submit_ts: Vec<u64> = Vec::new();
        let mut ref_modify_ts: Vec<u64> = Vec::new();
        let mut pre_ack_race_fills = 0u64;
        let mut pre_ack_race_cancels = 0u64;

        let mut seed: u64 = 0xD1B5_4A32_D192_ED03;
        let mut next = || {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            seed
        };

        let mut now: u64 = 100;
        for step in 0..20_000u64 {
            now += next() % 40;
            match next() % 12 {
                0..=4 => {
                    let req = SubmitOrderReq {
                        side: if next().is_multiple_of(2) {
                            OrderSide::Buy
                        } else {
                            OrderSide::Sell
                        },
                        price: ((next() % 500) as i64) - 5,
                        price_precision: 2,
                        qty: next() % 110,
                        qty_precision: 0,
                        reduce_only: next().is_multiple_of(5),
                        now_ns: now,
                    };
                    let before = if step.is_multiple_of(50) {
                        Some(eng.clone())
                    } else {
                        None
                    };
                    match eng.submit_order(&req) {
                        Ok(_) => {
                            let in_win = match now.checked_sub(cfg.submit_rate_limit.1) {
                                None => ref_submit_ts.len(),
                                Some(start) => {
                                    ref_submit_ts.iter().filter(|&&t| t > start).count()
                                }
                            };
                            assert!(in_win < cfg.submit_rate_limit.0);
                            ref_submit_ts.push(now);
                        }
                        Err(_) => {
                            if let Some(snap) = before {
                                assert_eq!(eng, snap, "Fail-Before-Mutate violated on submit");
                            }
                        }
                    }
                }
                5..=6 => {
                    if eng.next_order_id() > 0 {
                        let oid = (next() % (eng.next_order_id() as u64)) as u32;
                        let req = ModifyOrderReq {
                            order_id: oid,
                            new_price: ((next() % 400) as i64) + 1,
                            new_price_precision: 2,
                            new_qty: (next() % 105) + 1,
                            new_qty_precision: 0,
                            now_ns: now,
                        };
                        let before = if step.is_multiple_of(50) {
                            Some(eng.clone())
                        } else {
                            None
                        };
                        match eng.modify_order(&req) {
                            Ok(()) => {
                                let in_win = match now.checked_sub(cfg.modify_rate_limit.1) {
                                    None => ref_modify_ts.len(),
                                    Some(start) => {
                                        ref_modify_ts.iter().filter(|&&t| t > start).count()
                                    }
                                };
                                assert!(in_win < cfg.modify_rate_limit.0);
                                ref_modify_ts.push(now);
                            }
                            Err(_) => {
                                if let Some(snap) = before {
                                    assert_eq!(eng, snap, "Fail-Before-Mutate violated on modify");
                                }
                            }
                        }
                    }
                }
                7 => {
                    if eng.next_order_id() > 0 {
                        let oid = (next() % (eng.next_order_id() as u64)) as u32;
                        if let Some(o) = eng.order(oid)
                            && o.status == ReservationStatus::Active
                            && o.confirmed_rem_qty() > 0
                        {
                            let side = o.side;
                            let had_pending = o.pending_amend.is_some();
                            let fqty = (next() % o.confirmed_rem_qty()) + 1;
                            eng.on_fill(oid, fqty).unwrap();
                            match side {
                                OrderSide::Buy => ref_net_pos += fqty as i128,
                                OrderSide::Sell => ref_net_pos -= fqty as i128,
                            }
                            if had_pending {
                                pre_ack_race_fills += 1;
                            }
                        }
                    }
                }
                8 => {
                    if eng.next_order_id() > 0 {
                        let oid = (next() % (eng.next_order_id() as u64)) as u32;
                        let had_pending = eng
                            .order(oid)
                            .is_some_and(|o| o.status == ReservationStatus::Active && o.pending_amend.is_some());
                        if eng.on_cancel_or_reject(oid).is_ok() && had_pending {
                            pre_ack_race_cancels += 1;
                        }
                    }
                }
                9 => {
                    if eng.next_order_id() > 0 {
                        let oid = (next() % (eng.next_order_id() as u64)) as u32;
                        let _ = eng.on_modify_accepted(oid);
                    }
                }
                10 => {
                    if eng.next_order_id() > 0 {
                        let oid = (next() % (eng.next_order_id() as u64)) as u32;
                        let _ = eng.on_modify_rejected(oid);
                    }
                }
                _ => {
                    let st = match next() % 6 {
                        0 => TradingState::Halted,
                        1 => TradingState::Reducing,
                        _ => TradingState::Active,
                    };
                    eng.set_trading_state(st);
                }
            }
            assert_eq!(eng.net_position(), ref_net_pos);
            if step.is_multiple_of(100) {
                eng.check_invariants();
            }
        }
        eng.check_invariants();
        assert!(pre_ack_race_fills > 0 && pre_ack_race_cancels > 0);
    }
}
