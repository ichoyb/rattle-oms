//! Frozen benchmark/verification configurations shared identically across Rust and Rattle.
//! Mirrors `spec/SPECIFICATION.md` §3.2.

use crate::protocol::StreamKind;
use oms_core::risk::RiskConfig;
use oms_core::types::InstrumentSpec;

pub const ENGINE_VARIANT: &str = if cfg!(feature = "unsafe-unchecked") {
    "rust-unsafe-unchecked"
} else {
    "rust-safe"
};

pub const fn default_instrument() -> InstrumentSpec {
    InstrumentSpec {
        price_precision: 2,
        size_precision: 0,
        size_increment: 1,
        allow_negative_price: false,
        min_qty: Some(1),
        max_qty: Some(1_000),
        min_notional: Some(100),
        max_notional: Some(500_000),
    }
}

pub fn risk_config_for(kind: StreamKind, record_count: u64) -> RiskConfig {
    let max_orders = (record_count.min(2_000_000) as usize).max(16_384);
    match kind {
        StreamKind::Risk => RiskConfig {
            instrument: default_instrument(),
            max_notional_per_order: Some(250_000),
            max_position: 50_000,
            balance: 50_000_000,
            submit_rate_limit: (128, 1_000_000),
            modify_rate_limit: (128, 1_000_000),
            max_orders,
        },
        StreamKind::Stress => RiskConfig {
            instrument: default_instrument(),
            max_notional_per_order: Some(100_000),
            max_position: 2_000,
            balance: 1_000_000,
            submit_rate_limit: (16, 100_000),
            modify_rate_limit: (8, 100_000),
            max_orders,
        },
        StreamKind::Slicing => RiskConfig {
            instrument: default_instrument(),
            max_notional_per_order: Some(250_000),
            max_position: 50_000,
            balance: 50_000_000,
            submit_rate_limit: (256, 1_000_000),
            modify_rate_limit: (256, 1_000_000),
            max_orders: 1_024,
        },
    }
}

pub fn max_schedules_for(kind: StreamKind, record_count: u64) -> usize {
    match kind {
        StreamKind::Slicing => (record_count.min(500_000) as usize).max(4_096),
        _ => 1_024,
    }
}
