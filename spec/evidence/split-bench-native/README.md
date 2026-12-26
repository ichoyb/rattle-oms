# Native SPLIT replication on Linux x86-64

On 2026-12-26 UTC we ran the [six synthetic workloads](../../SPLIT_BENCHMARK.md)
twice on the same EC2 c7i.2xlarge in Tokyo. The lowest batch p50 depended on
the workload. Rattle O3 led both ordinary profiles. Local Rust with unchecked
indexing led both high fan-out profiles and the boundary case. Safe Rust led
the all-denied profile. All six rankings repeated. NautilusTrader was a
separate correctness comparison.

## Whole-batch p50 in milliseconds

Each cell shows run A followed by run B. Lower values mean less time for
that whole batch. Request counts vary by profile.

| Profile | Requests | Safe A / B | Unchecked A / B | Rattle O3 A / B |
|---|---:|---:|---:|---:|
| ordinary | 200,000 | 4.2354 / 4.2545 | 4.9815 / 4.9907 | 3.5195 / 3.5201 |
| ordinary_constrained | 200,000 | 4.8017 / 4.8036 | 5.2719 / 5.2553 | 3.4978 / 3.5083 |
| fanout | 16,384 | 4.8132 / 4.8107 | 4.2828 / 4.3015 | 4.7549 / 4.7721 |
| fanout_constrained | 16,384 | 5.0756 / 5.0667 | 4.5403 / 4.5531 | 4.7797 / 4.7758 |
| denied | 200,000 | 2.7662 / 2.7512 | 2.9497 / 2.9415 | 2.9951 / 2.9792 |
| boundary | 1,024 | 4.8030 / 4.8043 | 4.0564 / 4.0751 | 5.3159 / 5.3219 |

Each variant ran once in each of the six permutations per profile. Each of
those six processes had one excluded warmup and 20 timed batches. The pooled
p50 is the 60th of 120 sorted observations. Across the 18 profile/variant
pairs, the median absolute p50 change was 0.281% and the largest was 0.544%
(safe Rust, denied). Change is 100 × (B / A − 1). All observations are
retained in [run A](run-a.jsonl) and [run B](run-b.jsonl). See the
[process medians and batch percentiles](process-medians.md) and
[full comparison](comparison.json). Samples within one process are clustered.
The two runs share a host and a proof cache. They provide no estimate of
between-host variation.

The timer includes planning, emission and accumulation. Decoding, input
validation at the wire boundary and output are outside the timer. These
are synthetic batch durations. They cannot establish single-order latency,
live execution speed or a causal performance gain from proving a program
or changing bounds checks.

## Native host and verification

- Ubuntu 24.04.5 LTS, Linux 7.0.0-1021-aws, Xeon Platinum 8488C, 8 vCPUs,
  4 visible cores, 16 GiB nominal RAM, AVX2 and x86-64-v3 checks passed.
  The host ran the timed executables directly. Each run selected CPU 1.
  Both CPU 1 and its SMT sibling 5 had zero busy ticks in an eight-second
  sample before each invocation. A monitor pinned to CPU 0 sampled
  `/proc/stat` once per second. During the 12 full samples after the
  measurement driver started in each run, CPU 5 recorded zero busy ticks
  and neither CPU recorded steal time. Sampling cannot rule out shorter
  interruptions, frequency changes or hypervisor noise.
- Rust 1.99.1, musl, rust-lld, x86-64-v3. Each local indexing mode passed
  35 workspace tests, Clippy with warnings denied and 20,793 differential
  checks. The unproved Rattle runtime also matched the 20,793 cases.
  NautilusTrader at `bfa6e5455c894e4245c638418c55aa827bfc5635` used Rust
  1.100.1. Of 766 cases, 548 ordered plans matched and 217 denials agreed
  on status. The uncapped case produced one local slice of 17 and an
  upstream rejection.
- AnTT built from the pinned source and checked 28 declarations. The false
  sum was rejected. Rattle used the pinned third-party Abreto compiler for
  `3237c1496bb7566637d2bacf51c67d8c984d4e56`, Bazel 9.3.1 and a fresh Docker
  volume. The proof container had 6 CPUs and 12 GiB. Its cold correctness
  run reached 12,884,901,888 bytes of cgroup memory with no OOM events or
  kills. Some proof tasks queued for memory. A single successful build does
  not establish a minimum memory requirement.
- The generic SPLIT theorem and typing checks passed. The three-slice
  example emitted 4, 3, 3 for 10. The one-lot excess, FOK and short-buffer
  mutations failed their intended proof obligations. Each executable
  (`split3`, `split_replay`, `split_bench`) matched its verdict. The measured
  O3 target had fallback disabled. Eleven Rattle artifacts matched the C3
  rehearsal byte for byte. The kernel proof does not establish Rust
  equivalence or cover the complete parser, I/O and timer. Compiler
  bootstrap and independent backend rechecking remain untested.
- The [machine-code record](machine-code.json) and all three native ELFs
  matched across the two native runs. GNU objdump 2.42 found 587/558/1,066
  instructions and 0/1/31 conditional moves in [safe](assembly/safe.asm),
  [unchecked](assembly/unchecked.asm) and [Rattle](assembly/split_bench.asm).
  Both Rust ELF hashes differ from the emulated rehearsal. The safe
  `run_split` function matched all 2,724 bytes. In the unchecked function
  20 of 2,664 bytes differed. Using the same LLVM disassembler, all 13
  differing lines agreed after removing RIP-relative displacements and
  comments. This comparison makes no claim about other code in those ELFs.

## Reproduction and audit boundary

The frozen 93-file source archive has SHA-256
`439fad4703cbde0167ee40374c5b227a1b8eff09abd091b203729b7c32e64dc7`.
Repacking after the runs reproduced it byte for byte. Later documentation
edits change a fresh tar. The [77 execution inputs](inputs.sha256) stayed
identical. Follow [dependency preparation](../../SPLIT_REPRODUCTION.md#full-local-acceptance)
and the [native protocol](../../SPLIT_BENCHMARK.md#native-run-on-a-separately-authorized-machine).
Choose an idle physical core on the new host. The recorded commands used CPU 1.

```sh
./scripts/verify_rattle_docker.sh analyze
./scripts/verify_split_ready.sh
lscpu -e=CPU,CORE,SOCKET,ONLINE
./scripts/verify_split_bench.sh --native 1
./scripts/verify_split_bench.sh --native 1
for run in target/split-bench/run.*; do
  python3 -B reference/check_split_results.py "$run" --native
done
```

Use a clean source tree for these commands. The original gate and both
native runs agreed on the input manifest. Each run passed the native audit
on the instance and again after transfer, including 108 process medians,
108 warmups and 2,160 measured batches. All three programs passed the
regression stream and rejected all 14 malformed streams each. See the
[log excerpts](acceptance.txt) and [C3 comparison](c3-comparison.txt).

The compact evidence here excludes binaries and build trees. Verify it with
`shasum -a 256 -c SHA256SUMS` in this directory. Replaying the full audit
requires complete run directories. The local private archive contains all
488 checked files, including binaries, proofs, build outputs, setup commands,
environment records and raw logs. Its compressed SHA-256 is
`483d152a353151629cc35e5f3d95f7dc370518f3d3402e651fa29a6c3d670195`.
