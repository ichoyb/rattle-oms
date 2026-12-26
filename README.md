# rattle-oms

[![SPLIT CI](https://github.com/ichoyb/rattle-oms/actions/workflows/split.yml/badge.svg)](https://github.com/ichoyb/rattle-oms/actions/workflows/split.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

**SPLIT v0.1.1** · A research implementation of quantity-capped order slicing.
Given a total, a trading increment and size limits, the planner returns an ordered
list of quantities or a refusal. No market data, credentials or exchange connection
are involved.

For 10 lots, minimum 3, maximum 4 and increment 1, three slices are necessary.
Reserve 6 lots for the last two, emit 4, then reserve 3 of the remaining 6.

| Proposed output | Sum | Result |
|---|---:|---|
| `[4, 3, 3]` | 10 | Greedy, conserving and within bounds |
| `[4, 4, 3]` | 11 | Every individual slice fits, but one extra lot is ordered |
| `[3, 3, 4]` | 10 | Conserves quantity but violates greedy order |

## Try it

From a checkout on Linux or macOS with Make, Bash and Python 3.9+, run
`make audit` to recompute the two archived native runs. It uses the Python
standard library. No build, network or Docker is needed.

With Rust 1.99.1 installed, `make quick` compares both local Rust variants with
the Python model on 20,793 cases each and checks five intentionally broken
implementations. On success both variants print `20793 exact matches`.
For workspace formatting, tests, Clippy, replay and workload regeneration, run `make ci`.
Only the initial dependency fetch needs network access.

## What has been checked?

| Component | Evidence | Boundary |
|---|---|---|
| SPLIT in Rattle | [Decision and emission proof](spec/VERIFICATION_MATRIX.md#separate-rattle-proofs), executable verdicts and negative controls | Typed quantities, greedy output, short buffers and untouched suffix |
| Arithmetic in AnTT | [Minimum count, feasibility, quantity rejection and prefix optimality](spec/SPLIT_CONSERVATION.md#minimum-count-and-feasibility) | Independent natural-number model with aligned quantities |
| SPLIT in Rust | [Safe and unchecked variants](rust/oms-core/src/split.rs), differential checks and [test vectors](tests/vectors/split.tsv) | Empirical agreement, including refusals |
| NautilusTrader | [Pinned Rust fixture](spec/SPLIT_REPRODUCTION.md#upstream-comparison) | 548 matching plans, 217 shared denials by status, one uncapped difference |
| TWAP, risk and throttling | Rust baselines | Rattle drafts outside this release's proof and timing scope |

The unproved Rattle runtime also matches 20,793 requests. The separate
[proof build](spec/SPLIT_REPRODUCTION.md#rattle-proof-builds) checks the
implementation and its contract. Neither Rust equivalence nor end-to-end I/O
is proved. The compiler is a hash-pinned third-party build.
See [dependencies and trust assumptions](DEPENDENCIES.md).

## Native measurements

Two runs on one Xeon Platinum 8488C gave the same ordering within each of six
synthetic workloads. These are **whole-batch p50 times in milliseconds** from
run A. The [two-run report](spec/evidence/split-bench-native/README.md) includes
both data files, the sampling design and per-process medians.

| Profile | Requests | Rust safe | Rust unchecked | Rattle O3 |
|---|---:|---:|---:|---:|
| Ordinary | 200,000 | 4.2354 | 4.9815 | 3.5195 |
| Ordinary, tighter floor | 200,000 | 4.8017 | 5.2719 | 3.4978 |
| High fan-out | 16,384 | 4.8132 | 4.2828 | 4.7549 |
| High fan-out, tighter floor | 16,384 | 5.0756 | 4.5403 | 4.7797 |
| All denied | 200,000 | 2.7662 | 2.9497 | 2.9951 |
| Slice limit | 1,024 | 4.8030 | 4.0564 | 5.3159 |

The timer covers planning, emission and result accumulation. These results
describe the [frozen experiment](spec/evidence/README.md) on one VM. They
do not estimate live order latency, establish a cause for the rankings or
measure NautilusTrader. Releases v0.1.0 and v0.1.1 add arithmetic, tooling,
formatting checks and documentation while preserving the measured SPLIT Rust
and Rattle implementation sources.

## Reproduce the proof

Read the [setup guide](spec/SPLIT_REPRODUCTION.md) before downloading tools.
Use a trusted local Docker daemon with amd64 and AVX2, a regular user with
Docker access, Rust 1.99.1 via rustup, Clippy, rustfmt, curl, Git, a C/C++ build toolchain,
tar and lld on Linux. A cold proof reached its 12 GiB container limit.

```sh
make doctor-proof
make prepare
make arithmetic
make verify
```

`make prepare` fetches public dependencies, compiles AnTT, runs the upstream
fixture and prepares a Docker image and Bazel volume. It runs no cloud commands.
`make verify` runs the full offline correctness gate. For the separately proved
O3 target see the [benchmark protocol](spec/SPLIT_BENCHMARK.md).
`make rehearse` uses Docker without drawing native timing conclusions.
`make benchmark CPU=N` requires an idle CPU on a native Linux x86-64-v3 host.

## Architecture

```text
Typed request + instrument limits
                |
        SPLIT quantity planner
           /            \
     denial        ordered quantities

Rust core       -> CLI replay and benchmark
Rattle kernel   -> replay driver and proved O3 target
Python model    -> expected outcomes and workload locks
AnTT arithmetic -> independent list-model theorems
```

SPLIT chooses sizes. TWAP schedules execution in time. Risk admission and
reservation accounting are separate modules. The full Rattle OMS replay stub
deliberately exits nonzero. No trading pipeline is wired into the SPLIT tests.
For uncapped requests the [local specification](spec/SPECIFICATION.md#22-splitplan-exact-quantity-capped-slicing)
uses the total quantity while the pinned upstream fixture rejects them.

[Evidence index](spec/evidence/README.md) · [Contributing](CONTRIBUTING.md) ·
[Security](SECURITY.md) · [Code of Conduct](CODE_OF_CONDUCT.md) ·
[Citation](CITATION.cff) · [Release notes](CHANGELOG.md) · [Roadmap](ROADMAP.md)

Copyright 2026 rattle-oms contributors. Licensed under [Apache-2.0](LICENSE).
