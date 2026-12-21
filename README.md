# rattle-oms

Clean-room, fixed-point, deterministic **Pre-Trade Risk Gate + Sliding-Window Throttler + TWAP/SPLIT Order Slicing Kernel** aligned with [`nautechsystems/nautilus_trader`](https://github.com/nautechsystems/nautilus_trader)'s native Rust semantics (`crates/risk`, `crates/common/src/throttler.rs`, `crates/trading/src/algorithm/{twap,split}.rs`), designed for formal verification in **Anthropic Rattle** (commit [`3237c149`](https://github.com/anthropics/rattle/commit/3237c1496bb7566637d2bacf51c67d8c984d4e56)) and 1:1 zero-FFI benchmarking against Rust.

## Current Status

| Component | Status | Verification Evidence |
|---|---|---|
| `spec/SPECIFICATION.md` | Frozen v1 | Authoritative spec (invariants, rejection priority, `ROMS0001` wire format, frozen configs, canonical digests) |
| `rust/oms-core` (Safe & Unsafe) | Implemented (0 deps) | Pure domain kernel, single-commit risk pipeline, unit + 20k-step reference-oracle tests, Clippy `-D warnings` |
| `rust/oms-cli` (Zero-FFI harness) | Implemented (`sha2`) | Modular `ROMS0001` codec, race-covering generators, 100% Safe vs Unsafe SHA-256 digest parity |
| `rattle/` (AnTT specs & `.rt` drafts) | **Day-0 Draft (Not Yet Proved)** | Requires `x86-64-v3` Linux host with Rattle `3237c149` bootstrapped; stub replay binary exits non-zero |

## Quick Start (macOS / Linux — Rust Baseline & Parity)

```bash
chmod +x scripts/verify_local.sh
./scripts/verify_local.sh
```

## Architecture

- **`rust/oms-core`** (zero external dependencies):
  - `risk/{order,ledger,admission,mod}.rs`: single atomic pipeline (`candidate_order -> preview_transition -> unified admission -> commit`) enforcing `Halted`/`Reducing`/`reduce_only` headroom, FIX C.1.c/C.3.c dual-version amendments, and exact balance/position conservation.
  - `throttler.rs`: zero-allocation fixed ring-buffer sliding-window rate limiter (no `UnsafeCell`).
  - `split.rs` & `twap.rs`: exact quantity-capped (`<= 4,096` slices) and O(1) time-sliced order planners with zero ghost slices.
  - `indexing.rs`: crate-private Safe / `unsafe-unchecked` indexing isolation for bounds-check attribution.
- **`rust/oms-cli`** (`sha2` standard crate):
  - `protocol.rs`, `config.rs`, `generate.rs`, `replay.rs`, `digest.rs`, `bench.rs`, `main.rs`.

## License

Apache-2.0 (clean-room specification-compatible implementation; does not incorporate LGPL-3.0 source code).
