//! Test adapter for the SplitPlan API. This text format is separate from ROMS0001.

use std::io::{self, BufRead, Write};

use oms_core::split::{SplitOrderReq, SplitPlan};
use oms_core::types::{DenyReason, InstrumentSpec, MAX_SLICES, OrderType, TimeInForce};

fn optional(raw: &str) -> Option<u64> {
    (raw != "-").then(|| raw.parse().expect("invalid quantity"))
}

fn read_plan(line: &str) -> Result<SplitPlan, DenyReason> {
    let f: Vec<_> = line.split_whitespace().collect();
    assert_eq!(f.len(), 10, "invalid SPLIT vector: {line}");
    let inst = InstrumentSpec {
        price_precision: 2,
        size_precision: f[6].parse().unwrap(),
        size_increment: f[1].parse().unwrap(),
        allow_negative_price: false,
        min_qty: optional(f[2]),
        max_qty: optional(f[3]),
        min_notional: None,
        max_notional: None,
    };
    let req = SplitOrderReq {
        total_qty: f[0].parse().unwrap(),
        qty_precision: f[7].parse().unwrap(),
        order_type: match f[8] {
            "Market" => OrderType::Market,
            "Limit" => OrderType::Limit,
            _ => panic!("invalid order type: {line}"),
        },
        tif: match f[9] {
            "Gtc" => TimeInForce::Gtc,
            "Ioc" => TimeInForce::Ioc,
            "Fok" => TimeInForce::Fok,
            _ => panic!("invalid time in force: {line}"),
        },
        max_child_qty: optional(f[4]),
        display_qty: optional(f[5]),
    };
    SplitPlan::new(&inst, &req)
}

fn main() -> io::Result<()> {
    let mut stdout = io::BufWriter::new(io::stdout().lock());
    for line in io::stdin().lock().lines() {
        let line = line?;
        let plan = match read_plan(&line) {
            Err(reason) => {
                writeln!(stdout, "ERR {reason:?}")?;
                continue;
            }
            Ok(plan) => plan,
        };

        let n = plan.total_slices();
        assert!((1..=MAX_SLICES).contains(&n), "{line}");
        let mut out = vec![0; n + 2];
        out[n + 1] = u64::MAX;
        assert_eq!(
            plan.emit_slices(&mut out[..n - 1]),
            Err(DenyReason::OutputBufferTooSmall),
            "{line}"
        );
        assert!(out[..n].iter().all(|&v| v == 0), "short write: {line}");
        assert_eq!(plan.emit_slices(&mut out), Ok(n), "{line}");
        if out[n..] != [0, u64::MAX] {
            writeln!(stdout, "FAULT tail")?;
            continue;
        }
        write!(stdout, "OK")?;
        for v in &out[..n] {
            write!(stdout, " {v}")?;
        }
        writeln!(stdout)?;
    }
    stdout.flush()
}
