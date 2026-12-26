# SPLIT benchmark protocol

This experiment measures a batch of quantity-capped split requests. The subjects are the
two **local** Rust indexing variants and a proved Rattle O3 executable. NautilusTrader
is a separate correctness fixture. Keep the [original gate](SPLIT_REPRODUCTION.md)
and the performance experiment separate. Neither one sends orders.

## Preparation

Use the [release workflow](SPLIT_REPRODUCTION.md#release-workflow) to
automate setup. Keep the chosen Docker volume exported throughout. The
manual commands below remain available for reviewing individual steps.

Use an unpacked clean snapshot or a checkout. On Linux use x86-64-v3, a local Docker
daemon and a regular user with Docker access. For the rehearsal on Apple Silicon enable
Linux amd64 emulation with AVX2 exposed. Check that the source and prepared public
dependencies can be read by the non-root build container. Use a normal 022 umask.
The proof container defaults to at most 6 CPUs (capped at the daemon CPU
count) and 12 GiB. Override these with `SPLIT_DOCKER_CPUS` (whole CPUs) and
`SPLIT_DOCKER_MEM` (integer MiB or GiB with an m or g suffix). For example,
`SPLIT_DOCKER_CPUS=4 SPLIT_DOCKER_MEM=10g ./scripts/verify_split_bench.sh --rehearse`
uses a smaller proof container. Preflight rejects malformed or over-capacity
limits. Check other services' usage separately. The engine total is capacity,
not free memory. The driver logs actual cgroup limits and leaves daemon
settings unchanged. These variables do not adjust the measurement CPU.
Install GNU binutils or an LLVM objdump with x86-64 support on the host.
Set `OBJDUMP` to its executable path if it is not named `objdump`.
A populated Bazel cache can lower peak memory substantially. Do not size a cold
build or a source bootstrap from this peak.

1. Run [Docker preparation](SPLIT_REPRODUCTION.md#docker-preparation) then the
   [full local setup](SPLIT_REPRODUCTION.md#full-local-acceptance) through the
   dependency download and analysis phase. An explicit absolute `ANTT_ROOT`
   wins. Without it the scripts check `target/split-proof-16/upstream/antt`,
   `target/split-tools/antt`, then `../rattle/antt` for a checker and libraries.
   Invalid explicit overrides stop the run.
   Use the pinned unofficial compiler for this protocol. Use Rust 1.99.1 for
   local binaries to match this run. The upstream fixture has its own toolchain.
2. While public downloads are available, install the target for the active Rust toolchain
   and fetch the locked dependencies. Install the Clippy component for the frozen run.

```sh
rustup target add x86_64-unknown-linux-musl
rustup component add clippy rustfmt
cargo fetch --locked --target x86_64-unknown-linux-musl
```

3. After setup, run from the repository root. Each full invocation gets a fresh
   output directory. Neither command allocates cloud resources.

```sh
./scripts/verify_split_ready.sh --preflight
./scripts/rehearse_split.sh
```

The latter freezes a deterministic source tar in `target/split-bench/frozen.*/`,
extracts it into `clean/`, then runs both Rust test and Clippy configurations,
the original gate and the benchmark rehearsal in sequence. It reuses only the
prepared public tools and caches, including the Bazel volume and upstream Cargo
artifacts. It requires both source manifests to agree and a second source tar
to match byte for byte. It excludes build outputs, .git and the new benchmark
evidence from the tar. A source tar is sufficient to repeat with fresh dependencies.
The earlier 66-file and 74-file manifests describe their own source states.

For a benchmark-only rehearsal use `./scripts/verify_split_bench.sh --rehearse`.
The same static x86-64 Linux programs run in one offline, non-root container.
It labels the JSON as `rehearsal-only` and emits no comparative summaries.

## Native run on a separately authorized machine

Verify the source tar with `shasum -a 256 -c source.sha256` from its directory.
Extract into an empty directory. Complete the setup above on that machine.
Run the original verification gate first. Inspect the CPU list, choose an
available CPU with an idle sibling, and record any other machine load. For
example, if CPU 2 is available, run the following from the project root.

```sh
./scripts/verify_split_ready.sh
lscpu -e=CPU,CORE,SOCKET,ONLINE
./scripts/verify_split_bench.sh --native 2
```

This runs proof building in Docker and measurement on the Linux host. The
native option requires explicit CPU selection, checks architecture and feature
flags and rejects the known Apple emulation environment. An operator still
needs to confirm native execution. Affinity restricts the process and its
children but cannot reserve the host core, stabilize frequency or remove
scheduler and VM noise. Avoid competing jobs. Reproduce across fresh runs
before drawing speed conclusions. The [native Linux report](evidence/split-bench-native/README.md)
records a cold setup and two native runs on one host. The Apple Silicon
rehearsal only exercises the protocol.

## What is timed

Both standalone programs read identical little-endian ROMS0001 tag-13 bytes.
The compiler target is `//split_replay:split_bench` with `proved = True`,
`o3 = True`, `fallback = False`, `--define checked=off` and no added axioms.
A missing theorem, wrong verdict, bad input or changed accumulator stops the run.
The separate `split_replay` target remains at its original optimization setting.
The local Rust builds use the locked release profile, Thin LTO, one codegen unit,
`rust-lld`, musl and `-C target-cpu=x86-64-v3`. One build enables the
`unsafe-unchecked` indexing feature.

File input, decoding, request validation at the wire boundary, typed request
construction, buffer initialization and printing occur outside the timer.
Each timed batch plans every request, emits accepted quantities to a reused
4,096-slot buffer, and folds index, tag and output kind, decision, three
fields and every emitted quantity into a 64-bit accumulator. The independent
oracle checks all warmup and measured rows. A digest check outside timing
also covers the full Rattle trace and the two Rust canonical digests.

The accumulator costs time, especially for high fan-out. Rust retains its
instrument API and validates the frozen instrument. Rattle carries quantity
fields on each request. Layout, compiler, generated instructions, clock
implementations and residual checks can differ. This comparison cannot
attribute differences to proof checking or to bounds checks alone.
Unconfined parsing, timing and I/O have no end-to-end theorem.

## Synthetic inputs and sampling

[The lock](../reference/split_workloads.json) pins input and output hashes,
counts and accumulators. The original 4,108 records are for regression only.
Each binary must also reject the 14 malformed inputs on the benchmark path.
The additional profiles are synthetic and make no claim about real order flow.

| Profile | Requests | Accepted | Emitted slices | Purpose |
|---|---:|---:|---:|---|
| ordinary | 200,000 | 200,000 | 899,992 | 1–8 slices |
| ordinary_constrained | 200,000 | 200,000 | 899,992 | Same ordinary orders with tighter floors |
| fanout | 16,384 | 16,384 | 2,088,466 | 64–192 slices |
| fanout_constrained | 16,384 | 16,384 | 2,088,466 | Same high fan-out orders with tighter floors |
| denied | 200,000 | 0 | 0 | Precision, zero quantity, FOK, slice limit, infeasible minimum |
| boundary | 1,024 | 512 | 2,097,152 | Alternate 4,096 and 4,097 required slices |

### Reservation coverage

For an accepted order with total Q, cap U and N slices, the baseline final
slice is r = Q − U(N − 1). When N > 1 and floor(Q/N) > r, the paired row
uses floor(Q/N) as the display floor. All other fields stay fixed. Otherwise
the row remains unchanged. Restoring the original display word must recover
the baseline input hash. The canonical decision digest must also match,
including each index, status, count and quantity. The output digest must
change. Any denial in these pairs fails generation.

The oracle trace classifies each non-final slice by comparing available
quantity after reserving future minima with the effective cap. Only a strict
shortfall counts as a reduction. Equality is separate. The two rates use
affected requests divided by accepted requests and strict reductions divided
by non-final slices. A zero denominator is undefined. These are business
conditions computed outside timing, independent of the emitted instructions.

| Profile | Affected / accepted | Strict / non-final | Equal | Excess |
|---|---:|---:|---:|---:|
| ordinary | 0 / 200,000 | 0 / 699,992 | 829 | 699,163 |
| ordinary_constrained | 173,366 / 200,000 | 678,890 / 699,992 | 5,568 | 15,534 |
| fanout | 0 / 16,384 | 0 / 2,072,082 | 79 | 2,072,003 |
| fanout_constrained | 16,204 / 16,384 | 1,354,867 / 2,072,082 | 9,366 | 707,849 |
| denied | n/a | n/a | 0 | 0 |
| boundary | 0 / 512 | 0 / 2,096,640 | 2,096,640 | 0 |

### Process samples and machine code

Each profile uses all six permutations of the three variants. Every process
gets one excluded warmup and 20 measured batches. Each variant occupies
each position twice. Keep every raw observation, including outliers. The
120 samples per variant and profile are clustered in six processes.
Across the six profiles the run has 108 timed processes and 2,160 measured
batches. Each batch record stores one process median, the arithmetic mean
of the two central sorted times after excluding the warmup. Group by
profile and variant and retain all six process medians. The audit recomputes
each one. The native-only pooled p50, p95 and p99 use the nearest rank of **whole batch durations** in
nanoseconds. The p99 is descriptive at this sample size. Throughput is
total requests divided by total measured time including denials. Avoid
pooling profiles or interpreting these numbers as single-order latency.

Before measurement `reference/inspect_split.py` records the exact ELF hashes,
objdump version and flags, Rust run_split and Rattle main disassembly,
and hashes of the extracted text. Keep `machine-code.json` and `assembly/`
together. Missing, ambiguous or undecodable benchmark functions fail
inspection. Instruction counts cover entire functions including setup.
They cannot measure dynamic branch frequency, memory traffic or the
causal effect of proving. Repeat this inspection on the native artifacts.

Archive the complete `run.*/` folder with its `run.log`, `inputs.sha256`,
`results.jsonl`, binary files, verdicts and data. The JSONL contains
environment information, file hashes, verified results, the schedule and
all samples. Missing optional CPU fields are null. Only accept a zero exit,
a successful audit and an unchanged source manifest. Replay the audit with
`python3 -B reference/check_split_results.py RUN_DIR --rehearse` or
`--native` as appropriate. Use the source snapshot that produced the run.

## Compiler provenance

The pinned [upstream instructions](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#building-from-source)
estimate 4–6 hours on 12 cores and 32 GiB for source bootstrap. These are
upstream estimates for building the compiler. The SPLIT proof uses the
hash-pinned Abreto prebuilt. To assess source bootstrap separately, use a
**fresh full checkout** at the same revision including the x86 model,
Linux x86-64-v3, GNU tools, Bash 4.4+, gcc and rustup with network access.
The pinned AnTT toolchain selects nightly-2026-08-15.

```sh
(cd antt && rustup target add x86_64-unknown-linux-musl)
(cd rattle && ./bootstrap.sh)
```

The no-argument command starts with Cargo and AnTT, then builds the compiler
through stage 5 and compares stages 4 and 5 byte for byte. Providing an
existing compiler as an argument introduces trust in that binary. Bootstrap
replaces files in its own build directory. Never run it over the prebuilt
cache. Record any new hash and review the preflight pins in a separate
experiment. Equality of stages does not verify the compiler. AnTT, the Rust
toolchain, reference front end, semantics and build scripts remain trusted.
The upstream independent backend recheck is a separate procedure.
Neither bootstrap nor backend rechecking was performed here.

Optional `./scripts/verify_rattle_docker.sh diagnostic` compares the proved
ELF with a separate unproved O3 build of the same target in a disposable
container tree. It never executes the unproved candidate or counts it
towards proof or measurement results.
