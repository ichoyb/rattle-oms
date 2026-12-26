# SPLIT coverage and local rehearsal for issue 3

Both local runs exited zero. This evidence is from Apple Silicon running
x86-64 Linux under emulation. The benchmark collects whole-batch samples.
It supports no native ranking, causal claim about bounds checks or latency
claim for single orders. No cloud resources or trading connections were used.

## Reproduction

Use [the benchmark protocol](../../SPLIT_BENCHMARK.md) to prepare dependencies.
The following commands start at the repository root. The first command includes
the original correctness gate and the six-profile rehearsal. The second tests
resource overrides separately.

```sh
./scripts/rehearse_split.sh
SPLIT_DOCKER_CPUS=4 SPLIT_DOCKER_MEM=10g ./scripts/verify_split_bench.sh --rehearse
shasum -a 256 -c spec/evidence/split-bench-c3/inputs.sha256
(cd spec/evidence/split-bench-c3 && shasum -a 256 -c SHA256SUMS)
```

The [frozen run transcript](acceptance.txt) and [fresh proof transcript](fresh-proof.txt)
replace local checkout paths with `$ROOT` and remove trailing whitespace.
The raw [JSONL](results.jsonl), [machine-code report](machine-code.json) and
[assembly files](assembly/) retain their exact bytes. The source archive
excludes benchmark evidence, dependencies and Git state. The archive and
the full run folders remain in the local build area. The older
`split-bench.sha256` and `split-bench.jsonl` still refer to issue 2.

## C1 and C2. Paired inputs and coverage

All five prior input files including the original 4,108-record stream
matched the earlier snapshot byte for byte. For each pair, only the
display word may change. Both canonical decision hashes must match and
the emitted quantity hashes must differ. Across one pass of the six
benchmark profiles there were 633,792 requests, 433,280 accepted,
200,512 rejected and 8,074,068 emitted slices.

| Pair | Affected requests before and after | Strict reductions after / non-final slices | Emitted slices per profile |
|---|---:|---:|---:|
| Ordinary | 0 → 173,366 of 200,000 | 678,890 / 699,992 | 899,992 |
| High fan-out | 0 → 16,204 of 16,384 | 1,354,867 / 2,072,082 | 2,088,466 |

The independent oracle counts strict reductions before timing. Equality
is a separate case. All 2,096,640 non-final boundary slices were equal to
the cap. The denial profile had no eligible slices. The request counts
were also checked directly from the wire quantities using the condition
`N > 1 and Q - (N - 1) * U < floor`. See the [workload lock](../../../reference/split_workloads.json).

## C3. Resource and tool discovery

The default Docker proof cgroup reported 600000/100000 CPU and 12,884,901,888
memory bytes. The override reported 400000/100000 and 10,737,418,240 bytes.
See [override log](override.txt). Preflight rejected 1,000 CPUs and 1,000g
on the local engine before starting a proof container. Engine capacity
does not guarantee free RAM. The result does not establish cold build sizing.
The default run found the cached checker with ANTT_ROOT unset. In an isolated
extraction the source-tree location pointed at that same checker and ran
the real AnTT checks. A valid explicit location passed. A missing explicit
location exited 1 without falling back.

## C4. Process samples and machine code

All six process medians were independently recomputed for each of the 18
variant and profile combinations. Each process contributes 20 measured
batches after a separate warmup. The 108 process medians are in the
`process_median_ns` fields. All three ELF hashes agree between the
override run, the frozen run and the issue 2 binaries.

In this build the [safe Rust function](assembly/safe.asm) increments the
request pointer by 0x30 at 0x29ea0 and compares against 0x1003 at 0x29fb9.
The [unchecked function](assembly/unchecked.asm) retains the outer 0x1000
capacity comparison at 0x29dfc. [Rattle main](assembly/split_bench.asm)
indexes requests at a stride of 9 × 8 bytes at 0x4f1e and 0x4f29, calls
SplitPlan::new at 0x4f2d and checks capacity at 0x4f3f. The tail loop uses
a conditional move at 0x4e75. No separate per-store bounds test appears
in that loop. Layout and optimizer differences preclude attributing a
speed difference to proof alone. These addresses apply only to the
recorded artifacts. No native measurements were collected.

## C5 and C6. Verified artifacts and freeze

Each Rust configuration passed 35 workspace tests, Clippy and 20,793
differential cases. The separately labelled unproved runtime passed the
same differential cases. The upstream fixture returned 548 equal plans,
217 shared denials and one known uncapped difference. Standalone AnTT
checked 28 declarations and rejected the false sum. The one-lot excess,
FOK and short-buffer Rattle controls failed at their intended obligations.
All three benchmark programs rejected 14 malformed streams each.
The frozen rehearsal recorded 108 warmups and 2,160 measured batches.
Seven disposable corruptions were rejected, including a changed median,
coverage, ordering, accumulator, native label, missing process and altered
disassembly.

The frozen gate reused prepared Rust, upstream and Bazel caches. A separate
[offline rebuild](fresh-proof-command.txt) overlaid three empty temporary
directories on the project-specific Bazel outputs. The rebuild reused
the pinned upstream dependency cache. The library theorem,
typing and three sets of executable, theorem and verdict hashes matched
the frozen run. The optimized verdict used -O3 and --no-fallback.
The extra check overlapped part of the rehearsal. No timing inference
is drawn. The checker uses a hash-pinned third-party compiler. Neither
compiler bootstrap nor a cold Linux installation was attempted.

The pre-run and post-run source tar files were identical across 93 files.
The correctness and benchmark gates used identical 77-file manifests.

| Original local file | SHA-256 |
|---|---|
| source.tar | `439fad4703cbde0167ee40374c5b227a1b8eff09abd091b203729b7c32e64dc7` |
| inputs.sha256 | `d1dd5900f908579220402e55206d69137fcbca91f928b56c5ddc434efe4b5318` |
| results.jsonl | `c9d8c789335053f30dec006db5023f933e3eed42ba471e8e863e3c69151297c2` |
| machine-code.json | `a28fdd691d53e0e8845ecbf429aa74f56856c2dead3f6a4538d1943fb7bfdb1c` |
| acceptance.log | `54b2754ed88fb267a2d01fc9bfb63b110adf1117661490b25384784ca09d1da3` |
| fresh-proof.log | `3b8a087222fd8f7a74c12e779e2f6b78e737f2081b96a86a0e80b6f514b04a02` |
| run.log | `97ac330222b51ebda24c746e02d1233f8e79a4eee5d582f5fefb8150b8fe6859` |
| split_bench | `c41ae101239cfaa637b194e949364d915e896a72015e3646a81b5451b5ff7e46` |
