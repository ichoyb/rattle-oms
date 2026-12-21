//! Canonical verification digests (`sha2::Sha256`) and 64-bit bijective anti-DCE
//! accumulator owned cleanly by the harness layer (zero crypto code in `oms-core`).

use oms_core::risk::RiskEngine;
use oms_core::throttler::FixedThrottler;
use oms_core::twap::TwapEngine;
use sha2::{Digest, Sha256};

/// Golden-ratio odd constant (`MIX_CONST % 2 == 1`), making `mix_word(acc, ·)` a
/// strict bijection on `Z / 2^64 Z` for any fixed prior `acc`.
pub const MIX_CONST: u64 = 0x9E37_79B9_7F4A_7C15;
pub const MIX_ROT: u32 = 27;

#[inline(always)]
pub const fn mix_word(acc: u64, word: u64) -> u64 {
    acc.wrapping_add(word)
        .wrapping_mul(MIX_CONST)
        .rotate_left(MIX_ROT)
}

#[inline]
pub fn sha256_u64_le(h: &mut Sha256, v: u64) {
    h.update(v.to_le_bytes());
}

#[inline]
pub fn sha256_u8(h: &mut Sha256, v: u8) {
    h.update([v]);
}

pub fn hex_digest(bytes: &[u8; 32]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut s = String::with_capacity(64);
    for &b in bytes {
        s.push(HEX[(b >> 4) as usize] as char);
        s.push(HEX[(b & 0x0f) as usize] as char);
    }
    s
}

/// Canonical projection of `FixedThrottler` state matching `spec/SPECIFICATION.md` §3.3.
fn visit_throttler_state<F: FnMut(u64)>(t: &FixedThrottler, emit: &mut F) {
    emit(t.limit() as u64);
    emit(t.interval_ns());
    emit(t.stored_count() as u64);
    emit(t.last_ts());
    emit(t.recv_count());
    emit(t.sent_count());
    emit(t.dropped_count());
    for i in 0..t.stored_count() {
        emit(t.timestamp_at(i).unwrap_or(0));
    }
}

/// Canonical projection of `RiskEngine` business state matching `spec/SPECIFICATION.md` §3.3.
pub fn visit_risk_state<F: FnMut(u64)>(risk: &RiskEngine, emit: &mut F) {
    let l = risk.ledger();
    emit(risk.trading_state() as u64);
    emit(l.net_position as u64);
    emit((l.net_position >> 64) as u64);
    emit(l.pending_buy_qty as u64);
    emit((l.pending_buy_qty >> 64) as u64);
    emit(l.pending_sell_qty as u64);
    emit((l.pending_sell_qty >> 64) as u64);
    emit(l.total_reserved_notional as u64);
    emit((l.total_reserved_notional >> 64) as u64);
    emit(l.active_orders as u64);
    emit(l.active_reduce_only_buy as u64);
    emit(l.active_reduce_only_sell as u64);
    emit(risk.next_order_id() as u64);
    visit_throttler_state(risk.submit_throttler(), emit);
    visit_throttler_state(risk.modify_throttler(), emit);
    for s in risk.allocated_orders() {
        let exp = s.exposure();
        emit(s.status as u64);
        emit(s.side as u64);
        emit(s.reduce_only as u64);
        emit(s.confirmed_price as u64);
        emit(s.confirmed_total_qty);
        emit(s.cum_filled_qty);
        match s.pending_amend {
            Some(p) => {
                emit(1);
                emit(p.price as u64);
                emit(p.target_total_qty);
            }
            None => {
                emit(0);
                emit(0);
                emit(0);
            }
        }
        emit(exp.qty as u64);
        emit((exp.qty >> 64) as u64);
        emit(exp.notional as u64);
        emit((exp.notional >> 64) as u64);
    }
}

/// Canonical projection of `TwapEngine` business state matching `spec/SPECIFICATION.md` §3.3.
pub fn visit_twap_state<F: FnMut(u64)>(twap: &TwapEngine, emit: &mut F) {
    emit(twap.next_slot() as u64);
    emit(twap.active_count() as u64);
    for s in twap.allocated_slots() {
        emit(s.status as u64);
        emit(s.side as u64);
        emit(s.dispatched_slices as u64);
        emit(s.dispatched_qty);
        emit(s.remaining_qty);
        emit(s.next_trigger_ns);
        emit(s.plan.regular_prefix_count() as u64);
        emit(s.plan.regular_qty());
        emit(s.plan.final_regular_qty());
        emit(s.plan.extra_remainder_qty().unwrap_or(0));
        emit(s.plan.interval_ns());
        emit(s.plan.total_slices() as u64);
        emit(s.plan.total_qty());
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use oms_core::twap::TwapOrderReq;
    use oms_core::types::{InstrumentSpec, OrderSide, OrderType};

    #[test]
    fn mix_word_kat_and_single_bit_sensitivity() {
        let mut acc = 0u64;
        for w in [1u64, 2, u64::MAX, 0x0123_4567_89AB_CDEF] {
            acc = mix_word(acc, w);
        }
        assert_ne!(acc, 0);

        let base = mix_word(acc, 0x1234_5678_9ABC_DEF0);
        for bit in 0..64 {
            let flipped = mix_word(acc, 0x1234_5678_9ABC_DEF0 ^ (1u64 << bit));
            assert_ne!(flipped, base, "bit {bit} did not affect mix_word");
        }
    }

    #[test]
    fn canonical_twap_state_distinguishes_trigger_schedules() {
        let spec = InstrumentSpec {
            price_precision: 2,
            size_precision: 0,
            size_increment: 1,
            allow_negative_price: false,
            min_qty: Some(1),
            max_qty: Some(100),
            min_notional: None,
            max_notional: None,
        };
        let mut e1 = TwapEngine::new(4).unwrap();
        let mut e2 = TwapEngine::new(4).unwrap();
        e1.submit_primary(
            &spec,
            &TwapOrderReq {
                side: OrderSide::Buy,
                total_qty: 2,
                qty_precision: 0,
                order_type: OrderType::Market,
                horizon_ns: 2,
                interval_ns: 1,
                now_ns: 0,
            },
        )
        .unwrap();
        e2.submit_primary(
            &spec,
            &TwapOrderReq {
                side: OrderSide::Buy,
                total_qty: 2,
                qty_precision: 0,
                order_type: OrderType::Market,
                horizon_ns: 4,
                interval_ns: 2,
                now_ns: 0,
            },
        )
        .unwrap();
        let mut w1 = Vec::new();
        let mut w2 = Vec::new();
        visit_twap_state(&e1, &mut |w| w1.push(w));
        visit_twap_state(&e2, &mut |w| w2.push(w));
        assert_ne!(w1, w2);
    }
}
