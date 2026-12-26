//! Deterministic binary workload generators using typed event constructors.
//!
//! Notably, `gen_realistic_risk_stream` explicitly exercises pre-ack fills and cancels
//! on orders with pending amendments so dual-version accounting is stressed at scale.

use std::fs;
use std::path::Path;

use oms_core::risk::order::ReservationStatus;
use oms_core::risk::{ModifyOrderReq, RiskEngine, SubmitOrderReq};
use oms_core::types::{OrderSide, OrderType, TimeInForce, TradingState};

use crate::config::risk_config_for;
use crate::digest::hex_digest;
use crate::protocol::{EventRecord, StreamHeader, StreamKind, TypedEvent, write_stream};

const SEED_RISK: u64 = 0x5249_534B_0000_0001;
const SEED_SLICING: u64 = 0x534C_4943_0000_0002;
const SEED_STRESS: u64 = 0x5354_5253_0000_0003;

struct Rng(u64);

impl Rng {
    fn next_u64(&mut self) -> u64 {
        let mut x = self.0;
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        self.0 = x;
        x.wrapping_mul(0x2545_F491_4F6C_1DD1)
    }
}

pub fn gen_realistic_risk_stream(count: usize, seed: u64) -> Vec<EventRecord> {
    let mut rng = Rng(seed);
    let mut out = Vec::with_capacity(count);
    let mut shadow = RiskEngine::new(risk_config_for(StreamKind::Risk, count as u64))
        .expect("valid frozen risk config");
    let mut active_ids: Vec<u32> = Vec::with_capacity(256);
    let mut pending_amend_ids: Vec<u32> = Vec::with_capacity(64);
    let mut now_ns: u64 = 1_000_000;
    let mut mid_price: i64 = 10_000;

    for i in 0..count {
        let dt = if i % 400 < 20 {
            (rng.next_u64() % 1_500) + 200
        } else {
            (rng.next_u64() % 13_000) + 9_000
        };
        now_ns += dt;

        let step_px = (rng.next_u64() % 5) as i64 - 2;
        mid_price = (mid_price + step_px).clamp(200, 20_000);

        let r = rng.next_u64() % 100;
        let ev = if !pending_amend_ids.is_empty() && r < 26 {
            // Exercise all 4 dual-version paths on pending-amend orders:
            // pre-ack partial/full fill, pre-ack cancel, modify ack, and modify reject.
            let pos = (rng.next_u64() as usize) % pending_amend_ids.len();
            let oid = pending_amend_ids[pos];
            let sub = rng.next_u64() % 10;
            let confirmed_rem = shadow.order(oid).map_or(0, |o| o.confirmed_rem_qty());

            if sub < 2 && confirmed_rem > 0 {
                // Pre-ack fill racing against pending amendment!
                let fqty = if confirmed_rem == 1 || rng.next_u64().is_multiple_of(2) {
                    confirmed_rem
                } else {
                    (rng.next_u64() % (confirmed_rem - 1)) + 1
                };
                let _ = shadow.on_fill(oid, fqty);
                if shadow
                    .order(oid)
                    .is_none_or(|o| o.status != ReservationStatus::Active)
                {
                    pending_amend_ids.swap_remove(pos);
                }
                TypedEvent::RiskFill {
                    ts_ns: now_ns,
                    order_id: oid,
                    qty: fqty,
                }
            } else if sub == 2 {
                // Pre-ack cancel racing against pending amendment!
                pending_amend_ids.swap_remove(pos);
                let _ = shadow.on_cancel_or_reject(oid);
                TypedEvent::RiskCancel {
                    ts_ns: now_ns,
                    order_id: oid,
                }
            } else {
                pending_amend_ids.swap_remove(pos);
                let is_reject = sub == 3;
                if is_reject {
                    let _ = shadow.on_modify_rejected(oid);
                } else {
                    let _ = shadow.on_modify_accepted(oid);
                }
                if shadow
                    .order(oid)
                    .is_some_and(|o| o.status == ReservationStatus::Active)
                {
                    active_ids.push(oid);
                }
                if is_reject {
                    TypedEvent::RiskModifyReject {
                        ts_ns: now_ns,
                        order_id: oid,
                    }
                } else {
                    TypedEvent::RiskModifyAck {
                        ts_ns: now_ns,
                        order_id: oid,
                    }
                }
            }
        } else if r < 5 {
            let bad_qty = if rng.next_u64().is_multiple_of(2) {
                0
            } else {
                1_500
            };
            TypedEvent::RiskSubmit {
                ts_ns: now_ns,
                side: if rng.next_u64().is_multiple_of(2) {
                    OrderSide::Buy
                } else {
                    OrderSide::Sell
                },
                price: mid_price,
                price_precision: 2,
                qty: bad_qty,
                qty_precision: 0,
                reduce_only: false,
            }
        } else if active_ids.len() < 16 || (active_ids.len() < 96 && r < 48) {
            let net = shadow.net_position();
            let side = if net > 5_000 {
                OrderSide::Sell
            } else if net < -5_000 || rng.next_u64().is_multiple_of(2) {
                OrderSide::Buy
            } else {
                OrderSide::Sell
            };
            let px = (mid_price + ((rng.next_u64() % 11) as i64 - 5)).max(100);
            let max_qty_by_notional = (240_000u64 / (px as u64)).clamp(1, 200);
            let qty = (rng.next_u64() % max_qty_by_notional) + 1;
            let req = SubmitOrderReq {
                side,
                price: px,
                price_precision: 2,
                qty,
                qty_precision: 0,
                reduce_only: false,
                now_ns,
            };
            if let Ok(oid) = shadow.submit_order(&req) {
                active_ids.push(oid);
            }
            TypedEvent::RiskSubmit {
                ts_ns: now_ns,
                side,
                price: px,
                price_precision: 2,
                qty,
                qty_precision: 0,
                reduce_only: false,
            }
        } else if r < 66 && !active_ids.is_empty() {
            let pos = (rng.next_u64() as usize) % active_ids.len();
            let oid = active_ids.swap_remove(pos);
            let (new_px, new_qty) = if let Some(slot) = shadow.order(oid) {
                let npx = (slot.confirmed_price + ((rng.next_u64() % 7) as i64 - 3)).max(100);
                let max_q = (240_000u64 / (npx as u64)).clamp(1, 250);
                let min_q = (slot.cum_filled_qty + 1).min(max_q);
                let span = (max_q - min_q).max(1);
                let nq = min_q + (rng.next_u64() % span);
                (npx, nq)
            } else {
                (mid_price, 1)
            };
            let req = ModifyOrderReq {
                order_id: oid,
                new_price: new_px,
                new_price_precision: 2,
                new_qty,
                new_qty_precision: 0,
                now_ns,
            };
            if shadow.modify_order(&req).is_ok() {
                pending_amend_ids.push(oid);
            } else if shadow
                .order(oid)
                .is_some_and(|o| o.status == ReservationStatus::Active)
            {
                active_ids.push(oid);
            }
            TypedEvent::RiskModify {
                ts_ns: now_ns,
                order_id: oid,
                new_price: new_px,
                new_price_precision: 2,
                new_qty,
                new_qty_precision: 0,
            }
        } else if r < 86 && !active_ids.is_empty() {
            let pos = (rng.next_u64() as usize) % active_ids.len();
            let oid = active_ids[pos];
            let rem = shadow.order(oid).map_or(1, |o| o.confirmed_rem_qty());
            let fill_qty = if rem <= 1 || rng.next_u64().is_multiple_of(2) {
                rem.max(1)
            } else {
                (rng.next_u64() % (rem - 1)) + 1
            };
            let _ = shadow.on_fill(oid, fill_qty);
            if shadow
                .order(oid)
                .is_none_or(|o| o.status != ReservationStatus::Active)
            {
                active_ids.swap_remove(pos);
            }
            TypedEvent::RiskFill {
                ts_ns: now_ns,
                order_id: oid,
                qty: fill_qty,
            }
        } else {
            let oid = if !active_ids.is_empty() {
                let pos = (rng.next_u64() as usize) % active_ids.len();
                let id = active_ids.swap_remove(pos);
                let _ = shadow.on_cancel_or_reject(id);
                id
            } else {
                0
            };
            TypedEvent::RiskCancel {
                ts_ns: now_ns,
                order_id: oid,
            }
        };
        out.push(ev.to_record());
    }
    out
}

pub fn gen_stress_risk_stream(count: usize, seed: u64) -> Vec<EventRecord> {
    let mut rng = Rng(seed);
    let mut out = Vec::with_capacity(count);
    let mut now_ns: u64 = 1_000_000;
    let mut est_orders: u32 = 0;

    for i in 0..count {
        now_ns += rng.next_u64() % 2_000;
        let r = rng.next_u64() % 100;
        let ev = if i % 500 == 0 {
            let state = match (i / 500) % 4 {
                1 => TradingState::Reducing,
                2 => TradingState::Halted,
                _ => TradingState::Active,
            };
            TypedEvent::RiskSetState {
                ts_ns: now_ns,
                state,
            }
        } else if r < 48 || est_orders == 0 {
            est_orders = est_orders.saturating_add(1);
            let side = if rng.next_u64().is_multiple_of(2) {
                OrderSide::Buy
            } else {
                OrderSide::Sell
            };
            let qty = if r < 10 {
                (rng.next_u64() % 1_500) + 1
            } else {
                (rng.next_u64() % 250) + 1
            };
            let price = if r == 11 {
                0
            } else {
                ((rng.next_u64() % 400) as i64) + 100
            };
            TypedEvent::RiskSubmit {
                ts_ns: now_ns,
                side,
                price,
                price_precision: 2,
                qty,
                qty_precision: 0,
                reduce_only: rng.next_u64().is_multiple_of(8),
            }
        } else if r < 62 {
            let order_id = (rng.next_u64() % (est_orders as u64)) as u32;
            TypedEvent::RiskModify {
                ts_ns: now_ns,
                order_id,
                new_price: ((rng.next_u64() % 400) as i64) + 100,
                new_price_precision: 2,
                new_qty: (rng.next_u64() % 260) + 1,
                new_qty_precision: 0,
            }
        } else if r < 70 {
            let order_id = (rng.next_u64() % (est_orders as u64)) as u32;
            if rng.next_u64().is_multiple_of(3) {
                TypedEvent::RiskModifyReject {
                    ts_ns: now_ns,
                    order_id,
                }
            } else {
                TypedEvent::RiskModifyAck {
                    ts_ns: now_ns,
                    order_id,
                }
            }
        } else if r < 86 {
            let order_id = (rng.next_u64() % (est_orders as u64)) as u32;
            TypedEvent::RiskFill {
                ts_ns: now_ns,
                order_id,
                qty: (rng.next_u64() % 80) + 1,
            }
        } else {
            let order_id = (rng.next_u64() % (est_orders as u64)) as u32;
            TypedEvent::RiskCancel {
                ts_ns: now_ns,
                order_id,
            }
        };
        out.push(ev.to_record());
    }
    out
}

pub fn gen_slicing_stream(count: usize, seed: u64) -> Vec<EventRecord> {
    let mut rng = Rng(seed);
    let mut out = Vec::with_capacity(count);
    let mut now_ns: u64 = 10_000_000;
    let mut est_scheds: u32 = 0;

    for _ in 0..count {
        now_ns += (rng.next_u64() % 500_000) + 50_000;
        let r = rng.next_u64() % 100;
        let ev = if r < 22 || est_scheds == 0 {
            est_scheds = est_scheds.saturating_add(1);
            let interval_ns = ((rng.next_u64() % 5) + 1) * 1_000_000;
            let num_int = (rng.next_u64() % 24) + 1;
            let horizon_ns = interval_ns * num_int;
            TypedEvent::TwapSubmit {
                ts_ns: now_ns,
                side: if rng.next_u64().is_multiple_of(2) {
                    OrderSide::Buy
                } else {
                    OrderSide::Sell
                },
                order_type: if rng.next_u64().is_multiple_of(20) {
                    OrderType::Limit
                } else {
                    OrderType::Market
                },
                qty: (rng.next_u64() % 1_200) + 1,
                qty_precision: 0,
                horizon_ns,
                interval_ns,
            }
        } else if r < 68 {
            TypedEvent::TwapTick {
                ts_ns: now_ns,
                schedule_id: (rng.next_u64() % (est_scheds as u64)) as u32,
            }
        } else if r < 76 {
            TypedEvent::TwapCancel {
                ts_ns: now_ns,
                schedule_id: (rng.next_u64() % (est_scheds as u64)) as u32,
            }
        } else {
            TypedEvent::SplitPlanEmit {
                ts_ns: now_ns,
                side: if rng.next_u64().is_multiple_of(2) {
                    OrderSide::Buy
                } else {
                    OrderSide::Sell
                },
                order_type: OrderType::Limit,
                tif: if rng.next_u64().is_multiple_of(15) {
                    TimeInForce::Fok
                } else {
                    TimeInForce::Gtc
                },
                qty: (rng.next_u64() % 5_000) + 1,
                qty_precision: 0,
                max_child_qty: (rng.next_u64() % 200) + 5,
                display_qty: rng.next_u64() % 4,
            }
        };
        out.push(ev.to_record());
    }
    out
}

pub fn generate_all<F: FnMut(&str) -> Result<(), String>>(
    out_dir: &Path,
    full: bool,
    mut log_line: F,
) -> Result<(), String> {
    fs::create_dir_all(out_dir).map_err(|e| {
        format!(
            "failed to create output directory {}: {e}",
            out_dir.display()
        )
    })?;
    let (n_risk, n_slicing, n_stress) = if full {
        (2_000_000usize, 1_000_000usize, 2_000_000usize)
    } else {
        (500_000usize, 200_000usize, 500_000usize)
    };

    let specs = [
        (
            "01_risk_stream.bin",
            StreamKind::Risk,
            SEED_RISK,
            gen_realistic_risk_stream(n_risk, SEED_RISK),
        ),
        (
            "02_slicing_storm.bin",
            StreamKind::Slicing,
            SEED_SLICING,
            gen_slicing_stream(n_slicing, SEED_SLICING),
        ),
        (
            "03_stress_attack.bin",
            StreamKind::Stress,
            SEED_STRESS,
            gen_stress_risk_stream(n_stress, SEED_STRESS),
        ),
    ];

    let mut manifest = String::new();
    for (name, kind, seed, recs) in specs {
        let path = out_dir.join(name);
        let hdr = StreamHeader {
            kind,
            seed,
            record_count: recs.len() as u64,
            flags: u32::from(full),
        };
        let sha = write_stream(&path, hdr, &recs)
            .map_err(|e| format!("failed to write {}: {e}", path.display()))?;
        let hex = hex_digest(&sha);
        log_line(&format!(
            "generated {name}: records={} sha256={hex}",
            recs.len()
        ))?;
        manifest.push_str(&format!("{hex}  {name}  records={}\n", recs.len()));
    }
    let manifest_path = out_dir.join("MANIFEST.sha256");
    fs::write(&manifest_path, manifest)
        .map_err(|e| format!("failed to write {}: {e}", manifest_path.display()))?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::protocol::tag;

    #[test]
    fn realistic_risk_stream_covers_pre_ack_fill_and_cancel_races() {
        let recs = gen_realistic_risk_stream(10_000, SEED_RISK);
        let mut eng = RiskEngine::new(risk_config_for(StreamKind::Risk, 10_000)).unwrap();
        let mut race_fills = 0u64;
        let mut race_cancels = 0u64;

        for r in &recs {
            match r.tag {
                tag::RISK_SUBMIT => {
                    let _ = eng.submit_order(&SubmitOrderReq {
                        side: OrderSide::from_u8(r.side).unwrap(),
                        price: r.price,
                        price_precision: r.precision,
                        qty: r.qty,
                        qty_precision: r.aux_u32 as u8,
                        reduce_only: r.flags != 0,
                        now_ns: r.ts_ns,
                    });
                }
                tag::RISK_MODIFY => {
                    let _ = eng.modify_order(&ModifyOrderReq {
                        order_id: r.id,
                        new_price: r.price,
                        new_price_precision: r.precision,
                        new_qty: r.qty,
                        new_qty_precision: r.aux_u32 as u8,
                        now_ns: r.ts_ns,
                    });
                }
                tag::RISK_MODIFY_ACK => {
                    let _ = eng.on_modify_accepted(r.id);
                }
                tag::RISK_MODIFY_REJECT => {
                    let _ = eng.on_modify_rejected(r.id);
                }
                tag::RISK_FILL => {
                    let had_pending = eng.order(r.id).is_some_and(|o| {
                        o.status == ReservationStatus::Active && o.pending_amend.is_some()
                    });
                    if eng.on_fill(r.id, r.qty).is_ok() && had_pending {
                        race_fills += 1;
                    }
                }
                tag::RISK_CANCEL => {
                    let had_pending = eng.order(r.id).is_some_and(|o| {
                        o.status == ReservationStatus::Active && o.pending_amend.is_some()
                    });
                    if eng.on_cancel_or_reject(r.id).is_ok() && had_pending {
                        race_cancels += 1;
                    }
                }
                _ => {}
            }
        }
        eng.check_invariants();
        assert!(
            race_fills > 100,
            "expected pre-ack race fills, got {race_fills}"
        );
        assert!(
            race_cancels > 50,
            "expected pre-ack race cancels, got {race_cancels}"
        );
    }
}
