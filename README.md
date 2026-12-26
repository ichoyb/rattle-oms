# rattle-oms

A research kernel for deterministic order slicing and separate pre-trade controls.
The first experiment checks **quantity-capped order slicing (SPLIT)**. Given a
parent order and size limits, which quantities should be sent, in which order,
and when is a legal split impossible?

| Evidence | Result | Scope |
|---|---|---|
| Local Rust | Both indexing variants agree with Python on 20,793 requests each | Exact ordered quantities or denial codes |
| Rattle runtime | Same 20,793 matches, including 521,740 individual slices | `--unproved` execution |
| Rattle library | [`SplitPlan` theorem and typing checks passed](spec/evidence/split-ready.txt) | Exact quantity decisions, emission and short-buffer protection |
| Rattle executable | [`split3`](rattle/split3/src/main.rt) matches its verdict byte for byte. The one-lot mutation fails proof. | Sum of three slices for 9–12 lots |
| ROMS0001 SPLIT replay | 4,108 records, 72,363 slices, 14 invalid streams checked per binary | Both Rust variants and a Rattle executable linked to the proved library |
| AnTT | [Checked `plan_output`](rattle/arithmetic/Lib.antt) | Count, sum, bounds, increment alignment and greedy order for a mathematical emitter given a feasible plan |
| NautilusTrader Rust | 548 equal plans, 217 shared denials and one difference in 766 cases | Integer orders through a pinned upstream test fixture |

The [generic Rattle proof](rattle/split_kernel/proofs/Lib.antt) checks the
[actual loop](rattle/src/split.rt) for count, conservation, aligned bounds,
greedy order and preservation of the unused buffer. The [request contract](rattle/split_kernel/specs/Lib.antt) fixes plan fields
and error precedence. Equivalence to Rust and live execution remain outside
the proof. The recorded
run used an unofficial, hash-pinned Rattle compiler.

## Run the SPLIT checks

On macOS or Linux, use Bash, a recent stable Rust compiler with 2024 edition support
and Python 3.9+ (standard library only). From the repository root run

```sh
./scripts/verify_split.sh
```

This builds the zero-dependency core directly with `rustc` in a temporary directory.
It needs no Cargo cache, Python packages, network access, broker or market data.
The script compares both Rust indexing variants with an independent integer model
and compiles five deliberate faults in temporary copies. Any mismatch, failed
build or unexpected mutation result exits nonzero.

For a 10-lot order with a 3-lot minimum, 4-lot maximum and increment 1,
SPLIT returns `[4, 3, 3]`. A candidate `[4, 4, 3]` meets every individual
size limit yet allocates 11 lots. A different candidate `[3, 3, 4]` conserves
quantity but violates SPLIT's greedy ordering.

After [preparing the public dependencies](spec/SPLIT_REPRODUCTION.md), run
`./scripts/verify_split.sh --all-local` for the Rust, standalone AnTT, upstream
and unproved runtime comparisons. See the [captured run](spec/evidence/split-ready.txt).
Run the [proof builds and negative controls](spec/SPLIT_REPRODUCTION.md#rattle-proof-builds)
separately on Linux x86-64-v3 or via Docker. No trading credentials or market
feed are needed.

- [Verification matrix](spec/VERIFICATION_MATRIX.md) gives the exact coverage and limits.
- [SPLIT conservation experiment](spec/SPLIT_CONSERVATION.md) explains the loop invariant and proof boundaries.
- [Portable test vectors](tests/vectors/split.tsv) pin accepted prefixes and rejection reasons.

### Full local acceptance

After [preparing dependencies](spec/SPLIT_REPRODUCTION.md#full-local-acceptance),
run the following from the repository root.

```sh
./scripts/verify_split_ready.sh
```

The gate records input hashes and logs, runs the comparisons, then checks
the generic library, both executable verdicts and three deliberate faults.
The same pre-generated SPLIT stream goes to both Rust variants and the
[Rattle driver](rattle/split_replay/src/main.rt). Its I/O and timers are
outside the kernel contract. The recorded Docker run used x86-64 emulation
and supplies no native speed estimate.

## SPLIT benchmark

The [benchmark protocol](spec/SPLIT_BENCHMARK.md) compares both local Rust
indexing modes with a separately proved O3 Rattle executable. After setup,
run `./scripts/rehearse_split.sh` to freeze the source, rehearse the original
gate and audit the six synthetic workloads. The two paired controls keep
request and slice counts fixed while changing only the display floor. The
rehearsal records individual process medians and disassembly hashes for
all three Linux binaries. The rehearsal does not establish
native speed. Timing covers planning, emission and result accumulation.

[Two native Linux runs](spec/evidence/split-bench-native/README.md) on one
Xeon Platinum 8488C repeated the same ranking within each workload. Rattle
O3 had the lowest batch p50 for both ordinary profiles, unchecked Rust for
both high fan-out profiles and the boundary case, and safe Rust for denials.

The standalone AnTT [maximal_prefix theorem](rattle/arithmetic/Lib.antt)
compares a greedy allocation to **every** legal allocation of the same total
and length. The greedy cumulative quantity is at least as large at every
position. This checks the mathematical specification independently of the
executable benchmark.

## Scope and boundaries

Order slicing is the general task. `SPLIT` names the quantity-capped planner
in this project. It chooses sizes without a clock. `TWAP` schedules quantities
over a time horizon. These are independent execution components. Neither
authorizes trading or updates the risk ledger. The separate `RiskEngine`
checks order admission and tracks reservations. Replay exercises separate
events. It does not enforce an end-to-end route from each slice to risk admission.

[The local specification](spec/SPECIFICATION.md) defines the behavior under test.
[NautilusTrader](https://github.com/nautechsystems/nautilus_trader) is a design reference.
Our Rust implementation is independent. When both caps are absent, §2.2
uses the parent quantity. The [pinned upstream comparison](spec/SPLIT_REPRODUCTION.md#upstream-comparison)
observed a denial instead. No upstream equivalence is claimed.
The full OMS replay stub deliberately exits nonzero. Only the independent
SPLIT-only binary participates in this gate.

## Full Rust baseline and parity

With Cargo, Clippy and the workspace dependencies available, run the existing
workspace tests, replay digest comparisons and benchmark smoke checks separately.

```sh
./scripts/verify_local.sh
```

## Architecture

- **`rust/oms-core`** (zero external dependencies):
  - `risk/{order,ledger,admission,mod}.rs`: single atomic pipeline (`candidate_order -> preview_transition -> unified admission -> commit`) enforcing `Halted`/`Reducing`/`reduce_only` headroom, FIX C.1.c/C.3.c dual-version amendments, and exact balance/position conservation.
  - `throttler.rs`: zero-allocation fixed ring-buffer sliding-window rate limiter (no `UnsafeCell`).
  - `split.rs` & `twap.rs`: exact quantity-capped (`<= 4,096` slices) and O(1) time-sliced order planners with zero ghost slices.
  - `indexing.rs`: crate-private Safe / `unsafe-unchecked` indexing isolation for bounds-check attribution.
- **`rust/oms-cli`** (`sha2` dependency):
  - `protocol.rs`, `config.rs`, `generate.rs`, `replay.rs`, `digest.rs`, `bench.rs`, `main.rs`.

## License

Copyright 2026 rattle-oms contributors. Licensed under [Apache-2.0](LICENSE).
