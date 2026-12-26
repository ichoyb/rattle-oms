//! Benchmark timing loop verifying expected accumulator on every warmup and measured run.

use std::path::Path;
use std::time::Instant;

use oms_core::split::SplitPlan;
use oms_core::types::MAX_SLICES;

use crate::config::{ENGINE_VARIANT, default_instrument};
use crate::digest::hex_digest;
use crate::protocol::load_stream;
use crate::protocol::{EventRecord, StreamKind, tag};
use crate::replay::{ReplayState, RunStats, fold_final_acc, mix_step, run_verify, step_record};
use crate::replay::{StepDecision, split_request};

pub fn run_bench<F: FnMut(&str) -> Result<(), String>>(
    input: &Path,
    warmup: usize,
    iters: usize,
    mut log_line: F,
) -> Result<(), String> {
    if iters == 0 {
        return Err("--iters must be at least 1".to_string());
    }
    let mut secs = Vec::new();
    secs.try_reserve_exact(iters)
        .map_err(|_| format!("cannot allocate sample buffer for --iters {iters}"))?;

    let (header, records, file_sha) = load_stream(input)?;
    if records.is_empty() {
        return Err("cannot benchmark an empty workload (record_count == 0)".to_string());
    }
    let expected = run_verify(header, &records)?;

    let run_once = || -> Result<(u64, f64), String> {
        let mut state = ReplayState::new(header.kind, header.record_count)?;
        let mut stats = RunStats::default();
        let mut acc = 0u64;

        let t0 = Instant::now();
        for (idx, rec) in records.iter().enumerate() {
            let dec = step_record(&mut state, rec, &mut stats);
            acc = mix_step(acc, idx as u64, rec.tag, &dec, &state.split_buf);
        }
        let elapsed = t0.elapsed();
        let final_acc = fold_final_acc(&state, acc);
        Ok((final_acc, elapsed.as_secs_f64()))
    };

    for _ in 0..warmup {
        let (acc, _) = run_once()?;
        if acc != expected.expected_acc {
            return Err(format!(
                "warmup accumulator mismatch: got 0x{acc:016x}, expected 0x{:016x}",
                expected.expected_acc
            ));
        }
    }

    for _ in 0..iters {
        let (acc, dt) = run_once()?;
        if acc != expected.expected_acc {
            return Err(format!(
                "accumulator mismatch: got 0x{acc:016x}, expected 0x{:016x}",
                expected.expected_acc
            ));
        }
        secs.push(dt);
    }

    secs.sort_by(|a, b| a.total_cmp(b));
    let median = secs[secs.len() / 2];
    if median <= 0.0 {
        return Err("non-positive median timer duration; cannot compute throughput".to_string());
    }
    let min = secs[0];
    let max = *secs.last().unwrap();
    let mops_med = (records.len() as f64) / median / 1e6;
    let ns_per_op_med = (median * 1e9) / (records.len() as f64);

    log_line(&format!(
        "bench variant={ENGINE_VARIANT} kind={:?} records={} iters={} input_sha256={} acc=0x{:016x} median_ms={:.3} min_ms={:.3} max_ms={:.3} ns_per_op={:.2} throughput_mops={:.2}",
        header.kind,
        records.len(),
        iters,
        &hex_digest(&file_sha)[..16],
        expected.expected_acc,
        median * 1e3,
        min * 1e3,
        max * 1e3,
        ns_per_op_med,
        mops_med,
    ))
}

pub fn validate_split(kind: StreamKind, records: &[EventRecord]) -> Result<(), String> {
    if kind != StreamKind::Slicing || records.is_empty() {
        return Err("expected a nonempty Slicing stream".into());
    }
    for (i, r) in records.iter().enumerate() {
        if r.tag != tag::SPLIT_PLAN_EMIT {
            return Err(format!("unsupported SPLIT tag at record {i}"));
        }
        if split_request(r).is_none() {
            return Err(format!("invalid SPLIT enum at record {i}"));
        }
    }
    Ok(())
}

/// Row zero warms the same typed kernel as every measured row. The driver checks all rows.
pub fn run_split(
    path: &Path,
    rounds: usize,
    mut log: impl FnMut(&str) -> Result<(), String>,
) -> Result<(), String> {
    if !(1..=10_000).contains(&rounds) {
        return Err("SPLIT iterations must be in 1..=10000".into());
    }
    let (header, records, _) = load_stream(path)?;
    validate_split(header.kind, &records)?;
    let requests: Vec<_> = records.iter().map(|r| split_request(r).unwrap()).collect();
    let inst = default_instrument();
    let mut out = [0u64; MAX_SLICES];
    for run in 0..=rounds {
        let mut acc = 0;
        let start = Instant::now();
        for (i, req) in requests.iter().enumerate() {
            let (code, a, b, n) = match SplitPlan::new(&inst, req) {
                Err(e) => (0, u64::from(e.tag()), 0, 0),
                Ok(plan) => {
                    let n = plan
                        .emit_slices(&mut out)
                        .map_err(|e| format!("unexpected emit error: {e:?}"))?;
                    (1, n as u64, req.total_qty, n)
                }
            };
            let decision = StepDecision {
                code,
                a,
                b,
                c: 0,
                output_kind: if n == 0 { 0 } else { 2 },
                split_slices: n,
            };
            acc = mix_step(acc, i as u64, tag::SPLIT_PLAN_EMIT, &decision, &out);
        }
        let elapsed = start.elapsed();
        log(&format!("{run} {acc} {}", elapsed.as_nanos()))?;
    }
    Ok(())
}
