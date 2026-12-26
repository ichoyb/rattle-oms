# rattle-oms

Clean-room, fixed-point, deterministic pre-trade risk & order slicing kernel aligned with `nautechsystems/nautilus_trader` (`RiskEngine`, `Throttler`, `TWAP`, `SPLIT`), built for formal verification in Anthropic Rattle (pinned commit `3237c149`) and 1:1 empirical benchmarking against Rust.

## Repository Layout

- `spec/SPECIFICATION.md` — Single authoritative behavioral contract: fixed-point semantics, unified rejection priority, invariants, `ROMS0001` wire protocol, frozen configs, and canonical digest ordering.
- `rust/oms-core/` — Pure, **zero-dependency** deterministic domain kernel (`types`, private `indexing`, `throttler`, `split`, `twap`, and single-commit `risk/{mod,order,admission,ledger}`). Feature `unsafe-unchecked` isolates bounds checks for Experiment A.
- `rust/oms-cli/` — Modular zero-FFI harness (`main`, `protocol`, `config`, `generate`, `replay`, `digest` using `sha2`, `bench`).
- `rattle/` — SPLIT proofs, standalone AnTT arithmetic and other module drafts. See `spec/VERIFICATION_MATRIX.md` for proof scope and `spec/SPLIT_REPRODUCTION.md` for the pinned setup.
- `scripts/verify_local.sh` — Local verification gate with isolated `--target-dir` Safe/Unsafe builds, explicit variant assertions, Clippy `-D warnings`, digest parity, and smoke bench.

## Engineering Constraints

- **No invented execution strategy**: Business semantics strictly mirror NautilusTrader's native Rust `RiskEngine`, `Throttler`, `TWAP`, and `SPLIT` (clean-room Apache-2.0; never copy LGPL-3.0 source verbatim).
- **Strict layer separation**: `oms-core` stays zero-dependency and protocol/hash-agnostic; wire codecs, SHA-256 (`sha2`), generators, and benchmark harnesses live solely in `oms-cli`.
- **Single ledger write path & Fail-Before-Mutate**: Every `RiskEngine` mutation flows through `candidate_order -> RiskLedger::preview_transition -> validate -> commit`. Any denied call leaves state bit-for-bit unchanged.
- **No FFI for verified benchmarks**: All implementations run as standalone executables over identical pre-generated `ROMS0001` binary files.
- **Honest verification boundaries**: Never pretend placeholder targets succeeded; clearly distinguish Rust tests/parity from Linux `x86-64-v3` Rattle proof builds (`--define checked=off` + `SHA256(NAME.verdict)`).

## Common Commands

Use `make quick` for the focused offline check, `make ci` for both workspace configurations and the evidence audit, and `make verify` for the full local gate after preparation. Keep historical measurements bound to their original input manifests. See `spec/evidence/README.md`.

```bash
# Full local verification (isolated Safe & Unsafe builds, tests, Clippy, parity, smoke bench)
./scripts/verify_local.sh

# Targeted Rust checks
cargo test --workspace
cargo test --workspace --features oms-core/unsafe-unchecked
cargo clippy --workspace --all-targets -- -D warnings
```
