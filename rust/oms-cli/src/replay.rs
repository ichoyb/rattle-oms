//! Unified replay engine shared identically between `verify` and `bench`.

use oms_core::risk::{ModifyOrderReq, RiskEngine, SubmitOrderReq};
use oms_core::split::{SplitOrderReq, SplitPlan};
use oms_core::twap::{TwapEngine, TwapOrderReq, TwapTickOutcome};
use oms_core::types::{InstrumentSpec, MAX_SLICES, OrderSide, OrderType, TimeInForce, TradingState};
use sha2::{Digest, Sha256};

use crate::config::{default_instrument, max_schedules_for, risk_config_for};
use crate::digest::{mix_word, sha256_u8, sha256_u64_le, visit_risk_state, visit_twap_state};
use crate::protocol::{EventRecord, StreamHeader, StreamKind, tag};

const DENY_INVALID_RECORD: u64 = 253;
const DENY_UNKNOWN_TAG: u64 = 254;
const DENY_INVALID_STATE: u64 = 255;

pub struct ReplayState {
    pub inst: InstrumentSpec,
    pub risk: RiskEngine,
    pub twap: TwapEngine,
    pub split_buf: Vec<u64>,
}

impl ReplayState {
    pub fn new(kind: StreamKind, record_count: u64) -> Result<Self, String> {
        let inst = default_instrument();
        let risk = RiskEngine::new(risk_config_for(kind, record_count))
            .map_err(|e| format!("failed to initialize risk engine: {e:?}"))?;
        let twap = TwapEngine::new(max_schedules_for(kind, record_count))
            .map_err(|e| format!("failed to initialize twap engine: {e:?}"))?;
        Ok(Self {
            inst,
            risk,
            twap,
            split_buf: vec![0u64; MAX_SLICES],
        })
    }
}

#[derive(Default)]
pub struct RunStats {
    pub accepted: u64,
    pub denied: u64,
    pub slices_emitted: u64,
}

#[derive(Clone, Copy)]
pub struct StepDecision {
    pub code: u64,
    pub a: u64,
    pub b: u64,
    pub c: u64,
    pub output_kind: u8,
    pub split_slices: usize,
}

impl StepDecision {
    const fn simple(code: u64, a: u64, b: u64) -> Self {
        Self {
            code,
            a,
            b,
            c: 0,
            output_kind: 0,
            split_slices: 0,
        }
    }
}

#[inline]
const fn decode_order_enums(rec: &EventRecord) -> Option<(OrderSide, OrderType, TimeInForce)> {
    let Some(side) = OrderSide::from_u8(rec.side) else {
        return None;
    };
    let Some(order_type) = OrderType::from_u8(rec.order_type) else {
        return None;
    };
    let Some(tif) = TimeInForce::from_u8(rec.tif) else {
        return None;
    };
    Some((side, order_type, tif))
}

#[inline]
pub fn step_record(state: &mut ReplayState, rec: &EventRecord, stats: &mut RunStats) -> StepDecision {
    match rec.tag {
        tag::RISK_SET_STATE => {
            if let Some(st) = TradingState::from_u8(rec.flags) {
                state.risk.set_trading_state(st);
                stats.accepted += 1;
                StepDecision::simple(1, st as u64, 0)
            } else {
                stats.denied += 1;
                StepDecision::simple(0, DENY_INVALID_STATE, 0)
            }
        }
        tag::RISK_SUBMIT => {
            let Some((side, _order_type, _tif)) = decode_order_enums(rec) else {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 1);
            };
            let Ok(qty_precision) = u8::try_from(rec.aux_u32) else {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 2);
            };
            if (rec.flags & !1) != 0 {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 3);
            }
            let req = SubmitOrderReq {
                side,
                price: rec.price,
                price_precision: rec.precision,
                qty: rec.qty,
                qty_precision,
                reduce_only: (rec.flags & 1) != 0,
                now_ns: rec.ts_ns,
            };
            match state.risk.submit_order(&req) {
                Ok(oid) => {
                    stats.accepted += 1;
                    StepDecision::simple(1, oid as u64, rec.qty)
                }
                Err(reason) => {
                    stats.denied += 1;
                    StepDecision::simple(0, reason.tag() as u64, 0)
                }
            }
        }
        tag::RISK_MODIFY => {
            if decode_order_enums(rec).is_none() {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 4);
            }
            let Ok(new_qty_precision) = u8::try_from(rec.aux_u32) else {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 5);
            };
            let req = ModifyOrderReq {
                order_id: rec.id,
                new_price: rec.price,
                new_price_precision: rec.precision,
                new_qty: rec.qty,
                new_qty_precision,
                now_ns: rec.ts_ns,
            };
            match state.risk.modify_order(&req) {
                Ok(()) => {
                    stats.accepted += 1;
                    StepDecision::simple(1, rec.id as u64, rec.qty)
                }
                Err(reason) => {
                    stats.denied += 1;
                    StepDecision::simple(0, reason.tag() as u64, 0)
                }
            }
        }
        tag::RISK_FILL => match state.risk.on_fill(rec.id, rec.qty) {
            Ok(()) => {
                stats.accepted += 1;
                StepDecision::simple(1, rec.id as u64, rec.qty)
            }
            Err(reason) => {
                stats.denied += 1;
                StepDecision::simple(0, reason.tag() as u64, 0)
            }
        },
        tag::RISK_CANCEL => match state.risk.on_cancel_or_reject(rec.id) {
            Ok(()) => {
                stats.accepted += 1;
                StepDecision::simple(1, rec.id as u64, 0)
            }
            Err(reason) => {
                stats.denied += 1;
                StepDecision::simple(0, reason.tag() as u64, 0)
            }
        },
        tag::RISK_MODIFY_ACK => match state.risk.on_modify_accepted(rec.id) {
            Ok(()) => {
                stats.accepted += 1;
                StepDecision::simple(1, rec.id as u64, 0)
            }
            Err(reason) => {
                stats.denied += 1;
                StepDecision::simple(0, reason.tag() as u64, 0)
            }
        },
        tag::RISK_MODIFY_REJECT => match state.risk.on_modify_rejected(rec.id) {
            Ok(()) => {
                stats.accepted += 1;
                StepDecision::simple(1, rec.id as u64, 0)
            }
            Err(reason) => {
                stats.denied += 1;
                StepDecision::simple(0, reason.tag() as u64, 0)
            }
        },
        tag::TWAP_SUBMIT => {
            let Some((side, order_type, _tif)) = decode_order_enums(rec) else {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 6);
            };
            let req = TwapOrderReq {
                side,
                total_qty: rec.qty,
                qty_precision: rec.precision,
                order_type,
                horizon_ns: rec.param1,
                interval_ns: rec.param2,
                now_ns: rec.ts_ns,
            };
            match state.twap.submit_primary(&state.inst, &req) {
                Ok(d) => {
                    stats.accepted += 1;
                    stats.slices_emitted += 1;
                    StepDecision {
                        code: 1,
                        a: d.schedule_id as u64,
                        b: ((d.slice_index as u64) << 1) | (d.is_final_primary as u64),
                        c: d.qty,
                        output_kind: 1,
                        split_slices: 0,
                    }
                }
                Err(reason) => {
                    stats.denied += 1;
                    StepDecision::simple(0, reason.tag() as u64, 0)
                }
            }
        }
        tag::TWAP_TICK => match state.twap.on_tick(rec.id, rec.ts_ns) {
            TwapTickOutcome::Dispatched(d) => {
                stats.accepted += 1;
                stats.slices_emitted += 1;
                StepDecision {
                    code: 1,
                    a: d.schedule_id as u64,
                    b: ((d.slice_index as u64) << 1) | (d.is_final_primary as u64),
                    c: d.qty,
                    output_kind: 1,
                    split_slices: 0,
                }
            }
            TwapTickOutcome::NotDue => StepDecision::simple(2, rec.id as u64, 0),
            TwapTickOutcome::NoOp => StepDecision::simple(3, rec.id as u64, 0),
        },
        tag::TWAP_CANCEL => match state.twap.cancel_primary(rec.id) {
            Ok(rem) => {
                stats.accepted += 1;
                StepDecision::simple(1, rec.id as u64, rem)
            }
            Err(reason) => {
                stats.denied += 1;
                StepDecision::simple(0, reason.tag() as u64, 0)
            }
        },
        tag::SPLIT_PLAN_EMIT => {
            let Some((_side, order_type, tif)) = decode_order_enums(rec) else {
                stats.denied += 1;
                return StepDecision::simple(0, DENY_INVALID_RECORD, 7);
            };
            let req = SplitOrderReq {
                total_qty: rec.qty,
                qty_precision: rec.precision,
                order_type,
                tif,
                max_child_qty: if rec.param1 == 0 {
                    None
                } else {
                    Some(rec.param1)
                },
                display_qty: if rec.param2 == 0 {
                    None
                } else {
                    Some(rec.param2)
                },
            };
            match SplitPlan::new(&state.inst, &req)
                .and_then(|plan| plan.emit_slices(&mut state.split_buf))
            {
                Ok(n) => {
                    stats.accepted += 1;
                    stats.slices_emitted += n as u64;
                    StepDecision {
                        code: 1,
                        a: n as u64,
                        b: req.total_qty,
                        c: 0,
                        output_kind: 2,
                        split_slices: n,
                    }
                }
                Err(reason) => {
                    stats.denied += 1;
                    StepDecision::simple(0, reason.tag() as u64, 0)
                }
            }
        }
        _ => {
            stats.denied += 1;
            StepDecision::simple(0, DENY_UNKNOWN_TAG, 0)
        }
    }
}

#[inline]
pub fn mix_step(mut acc: u64, idx: u64, rec_tag: u8, dec: &StepDecision, split_buf: &[u64]) -> u64 {
    acc = mix_word(acc, idx);
    acc = mix_word(acc, ((rec_tag as u64) << 8) | (dec.output_kind as u64));
    acc = mix_word(acc, dec.code);
    acc = mix_word(acc, dec.a);
    acc = mix_word(acc, dec.b);
    acc = mix_word(acc, dec.c);
    if dec.output_kind == 2 {
        for &s in &split_buf[..dec.split_slices] {
            acc = mix_word(acc, s);
        }
    }
    acc
}

pub fn fold_final_acc(state: &ReplayState, mut acc: u64) -> u64 {
    visit_risk_state(&state.risk, &mut |w| acc = mix_word(acc, w));
    visit_twap_state(&state.twap, &mut |w| acc = mix_word(acc, w));
    acc
}

pub struct VerifySummary {
    pub stats: RunStats,
    pub decision_digest: [u8; 32],
    pub output_digest: [u8; 32],
    pub state_digest: [u8; 32],
    pub expected_acc: u64,
}

/// Runs full verification over already-decoded (and timestamp-validated) records.
pub fn run_verify(header: StreamHeader, records: &[EventRecord]) -> Result<VerifySummary, String> {
    let mut state = ReplayState::new(header.kind, header.record_count)?;
    let mut stats = RunStats::default();
    let mut dec_hasher = Sha256::new();
    let mut out_hasher = Sha256::new();
    let mut acc = 0u64;

    for (idx, rec) in records.iter().enumerate() {
        let dec = step_record(&mut state, rec, &mut stats);
        let idx_u64 = idx as u64;
        sha256_u64_le(&mut dec_hasher, idx_u64);
        sha256_u8(&mut dec_hasher, rec.tag);
        sha256_u8(&mut dec_hasher, dec.output_kind);
        sha256_u64_le(&mut dec_hasher, dec.code);
        sha256_u64_le(&mut dec_hasher, dec.a);
        sha256_u64_le(&mut dec_hasher, dec.b);
        sha256_u64_le(&mut dec_hasher, dec.c);

        if dec.output_kind == 1 {
            sha256_u64_le(&mut out_hasher, idx_u64);
            sha256_u8(&mut out_hasher, 1);
            sha256_u64_le(&mut out_hasher, dec.a);
            sha256_u64_le(&mut out_hasher, dec.b);
            sha256_u64_le(&mut out_hasher, dec.c);
        } else if dec.output_kind == 2 {
            sha256_u64_le(&mut out_hasher, idx_u64);
            sha256_u8(&mut out_hasher, 2);
            sha256_u64_le(&mut out_hasher, dec.split_slices as u64);
            for &s in &state.split_buf[..dec.split_slices] {
                sha256_u64_le(&mut out_hasher, s);
            }
        }

        acc = mix_step(acc, idx_u64, rec.tag, &dec, &state.split_buf);
    }

    state.risk.check_invariants();

    let mut st_hasher = Sha256::new();
    visit_risk_state(&state.risk, &mut |w| sha256_u64_le(&mut st_hasher, w));
    visit_twap_state(&state.twap, &mut |w| sha256_u64_le(&mut st_hasher, w));
    let final_acc = fold_final_acc(&state, acc);

    Ok(VerifySummary {
        stats,
        decision_digest: dec_hasher.finalize().into(),
        output_digest: out_hasher.finalize().into(),
        state_digest: st_hasher.finalize().into(),
        expected_acc: final_acc,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::protocol::TypedEvent;

    #[test]
    fn rejects_invalid_order_enums_without_mutation() {
        let mut state = ReplayState::new(StreamKind::Risk, 16).unwrap();
        let mut stats = RunStats::default();
        let mut bad_order_type = EventRecord::zero(tag::RISK_SUBMIT, 10);
        bad_order_type.order_type = 2;
        bad_order_type.precision = 2;
        bad_order_type.qty = 1;
        bad_order_type.price = 100;
        assert_eq!(step_record(&mut state, &bad_order_type, &mut stats).code, 0);
        assert_eq!(state.risk.next_order_id(), 0);

        let mut bad_twap_tif = EventRecord::zero(tag::TWAP_SUBMIT, 10);
        bad_twap_tif.tif = 3;
        bad_twap_tif.qty = 1;
        bad_twap_tif.param1 = 1;
        bad_twap_tif.param2 = 1;
        assert_eq!(step_record(&mut state, &bad_twap_tif, &mut stats).code, 0);
        assert_eq!(state.twap.next_slot(), 0);
    }

    #[test]
    fn accumulator_distinguishes_decision_tags_and_twap_order() {
        let hdr = StreamHeader {
            kind: StreamKind::Risk,
            seed: 1,
            record_count: 3,
            flags: 0,
        };
        let buy = TypedEvent::RiskSubmit {
            ts_ns: 1,
            side: OrderSide::Buy,
            price: 100,
            price_precision: 2,
            qty: 1,
            qty_precision: 0,
            reduce_only: false,
        }
        .to_record();
        let v_a = run_verify(
            hdr,
            &[
                buy,
                TypedEvent::RiskSetState {
                    ts_ns: 2,
                    state: TradingState::Active,
                }
                .to_record(),
                TypedEvent::RiskCancel {
                    ts_ns: 3,
                    order_id: 0,
                }
                .to_record(),
            ],
        )
        .unwrap();
        let v_b = run_verify(
            hdr,
            &[
                buy,
                TypedEvent::RiskCancel {
                    ts_ns: 2,
                    order_id: 0,
                }
                .to_record(),
                TypedEvent::RiskSetState {
                    ts_ns: 3,
                    state: TradingState::Active,
                }
                .to_record(),
            ],
        )
        .unwrap();
        assert_ne!(v_a.decision_digest, v_b.decision_digest);
        assert_ne!(v_a.expected_acc, v_b.expected_acc);

        let shdr = StreamHeader {
            kind: StreamKind::Slicing,
            seed: 1,
            record_count: 4,
            flags: 0,
        };
        let submit = TypedEvent::TwapSubmit {
            ts_ns: 0,
            side: OrderSide::Buy,
            order_type: OrderType::Market,
            qty: 2,
            qty_precision: 0,
            horizon_ns: 2,
            interval_ns: 1,
        }
        .to_record();
        let t0 = TypedEvent::TwapTick {
            ts_ns: 1,
            schedule_id: 0,
        }
        .to_record();
        let t1 = TypedEvent::TwapTick {
            ts_ns: 1,
            schedule_id: 1,
        }
        .to_record();
        let sa = run_verify(shdr, &[submit, submit, t0, t1]).unwrap();
        let sb = run_verify(shdr, &[submit, submit, t1, t0]).unwrap();
        assert_ne!(sa.decision_digest, sb.decision_digest);
        assert_ne!(sa.output_digest, sb.output_digest);
        assert_ne!(sa.expected_acc, sb.expected_acc);
    }
}
