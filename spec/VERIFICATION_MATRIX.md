# SPLIT verification matrix

Run `./scripts/verify_split.sh` from the repository root. Set `PYTHON` to
select an interpreter. The script prints the compiler and interpreter versions.
The subject is the local [Rust SplitPlan](../rust/oms-core/src/split.rs) API
under [§2.2](SPECIFICATION.md#22-splitplan-exact-quantity-capped-slicing).

[Recorded macOS run](evidence/split-ready.txt) — 20,793 matches per variant,
including 10,672 plans and 10,121 denials. All five negative controls were detected.

| Property | Executable evidence | Limit |
|---|---|---|
| Count and greedy order | Enumerate every ordered partition in the small grid. Select the shortest, then the lexicographically largest. Compare the whole ordered prefix. | Finite grid |
| Conservation and legal sizes | [Python model](../reference/split.py) assigns each slice its minimum and distributes surplus by quotient and remainder. Rust instead reserves future minima. | Arbitrary-precision expected values for the tested inputs |
| Precision, step, rounded bounds, display and child caps | [Named vectors](../tests/vectors/split.tsv) plus deterministic sampling | Typed order requests only |
| Rejections | Compare the exact Rust denial name, including FOK before the count limit | Includes local API behavior beyond the numerical guarantees of §2.2 |
| Capacity and frame | [Probe](../rust/oms-cli/examples/split_probe.rs) tries a buffer one slot short on every accepted plan, checks for an unchanged buffer and then checks the returned count and two tail sentinels on success | Observable writes on these inputs |
| Arithmetic boundaries | Explicit 4,096 and 4,097 slice cases, full-width quantities, step and display rounding near `u64::MAX` | No general overflow or memory-safety proof |

## Additional arithmetic checks

[Independent AnTT arithmetic](SPLIT_CONSERVATION.md#minimum-count-and-feasibility)
also covers minimum count, constructive feasibility and impossibility under
a binding quantity floor. Its preconditions exclude trading policies and
configuration validation. The [evidence index](evidence/README.md) separates
the earlier 77-file benchmark from the v0.1.0 release tree.

## Reproduction details

The [runner](../reference/verify_split.py) checks 36 named vectors and a generated
4,096-slice case. TSV quantities are raw integers. A dash represents an absent
optional value. An explicit zero child cap is invalid at the Rust API even
though the separate ROMS0001 wire protocol uses zero to encode absence.
Expected output is a comma-separated list or a denial name.

The exhaustive grid covers 1–12 units, 21 pairs of lower and upper bounds
from 1–6 units inclusive, and increments 1, 2 and 3. All 756 cases use
Limit/GTC with no additional caps. The runner also samples 20,000 cases
using Python's seeded RNG (`0x53504C4954`). It prints the failing input and
the expected and actual replies on a mismatch. Record the Python version
and the failing row for reproduction. The recorded 20,793 rows include 20,724 unique requests.

Both builds use the same source with and without `feature="unsafe-unchecked"`.
The probe reads the ten input fields between `name` and `expected` on each
line and emits the ordered quantities or a denial. This adapter is for correctness
checks only. Binary replay uses the separate ROMS0001 format.

## Negative controls

Each mutation starts from a fresh copy of the original SPLIT source in a
temporary tree. The safe Rust probe must compile, exit successfully and
produce exactly the predicted discrepancy. A crash or build failure fails the gate.

| Change | Vector | Required observation |
|---|---|---|
| Add one lot to the second slice | ten | `[4,4,3]` instead of `[4,3,3]` |
| Halve the reserved minimum | ten | `[4,4,2]` |
| Swap the first two quantities | ten | `[3,4,3]` |
| Overwrite the first untouched slot | ten | Tail mismatch |
| Allow a three-slice FOK order | fok_multiple | Plan returned despite expected `FokCannotSplit` |

## Additional checks

[Full local run](evidence/split-ready.txt) via `./scripts/verify_split.sh --all-local`.
Each stage fails on unexpected results. See [setup and commands](SPLIT_REPRODUCTION.md).

| Stage | Comparison | Exclusions |
|---|---|---|
| Rattle runtime | Same corpus SHA-256 as Rust, same exact replies, short buffers and two tail sentinels, five independently compiled mutants | No proof, FFI or timing data |
| Standalone AnTT | [General emitter theorem](SPLIT_CONSERVATION.md#checked-arithmetic) plus an expected type error for the false sum | Requires an already feasible plan, pure list model only |
| Pinned NautilusTrader | 756 grid rows and 10 named cases, with one required difference | No equivalence of denial reasons, decimals or routing |

TWAP, risk admission, exchange behavior and performance are outside this gate.
The [Bazel proof build](SPLIT_REPRODUCTION.md#rattle-proof-builds) runs separately.

## Separate Rattle proofs

[Recorded build and negative control](evidence/split-ready.txt) using the pinned
upstream source and an unofficial compiler. These checks apply to Rattle only.

| Target | Checked property | Boundary |
|---|---|---|
| `//split_kernel:split_kernel` | The decision equals the request specification. Successful plans satisfy `split_bounds_ok`. The fallible wrapper denies undersized buffers without writes. For a sufficiently long buffer, `emit_slices` preserves length and suffix, returns the planned count and writes an aligned, bounded, conserving, greedy prefix. | Library theorem and typing checks. Quantity-only typed requests. No executable verdict for a library. |
| `//split3:split3` | Three returned quantities sum to the input for totals 9–12. The ELF matches its verdict. | `main` is unconfined. Printing `4 3 3` is a runtime observation. |
| Temporary `split3` mutation | Checker identifies a failing postcondition for total 10 with fields 4, 4, 3. | Only the expected counterexample passes the script. |
| Temporary kernel mutation | Both an incorrect FOK denial and an early buffer write fail their respective clauses. | Two named proof obligations must fail. |
| `//split_replay:split_replay` | Executable and verdict match. The driver invokes the checked generic library. | Unconfined parsing, I/O and timing have no end-to-end correctness theorem. |

## Binary replay and readiness

The [SPLIT-only profile](SPECIFICATION.md#34-split-only-replay-profile) uses
a 4,108-record stream. All three binaries match the independent decision
and ordered output digests and the step accumulator for 2,491 accepted
orders, 1,617 denials and 72,363 slices. The checker compares Rattle's
entire trace with expected bytes. Rust also checks the final state fold
between its two variants. Every binary rejects 14 bad streams with the
expected diagnostic, exit status and no partial stdout.

The [aggregate gate](../scripts/verify_split_ready.sh) rechecks the source
manifest after all stages. It verifies one warmup and three repetitions
for each binary. No timing result from emulation is used for a performance
comparison. The full OMS replay stub and other trading modules remain out of scope.

## Additional benchmark checks

The [benchmark protocol](SPLIT_BENCHMARK.md) adds a separately proved
`//split_replay:split_bench` O3 executable, typed Rust measurements,
six synthetic workloads, audited reservation counts, per-process medians
and disassembly hashes. The original
gate retains the same 4,108 inputs. See also the independent
[prefix optimality theorem](SPLIT_CONSERVATION.md#prefix-optimality).
