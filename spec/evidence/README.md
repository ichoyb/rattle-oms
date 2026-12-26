# How to review the evidence

Start with the [native report](split-bench-native/README.md) and run
`make audit` from the repository root. The audit checks the published index,
the 12 files it identifies, assembly descriptions and recorded hashes. It
recomputes both runs' schedules, outcomes, process medians, nearest-rank
percentiles, throughput and changes using the underlying samples. It requires
the current workload lock to match the historical measurements.

The compact audit cannot reconstruct missing ELF bytes or prove the host
environment. For a complete new run, keep the directories produced by
`make verify` and `make benchmark CPU=N`. Use the
[full audit](../../reference/check_split_results.py) on each result directory.
Independent rebuilds can yield different ELF hashes across toolchains.

## Which version produced which evidence?

| Record | Scope |
|---|---|
| [Native report and two raw logs](split-bench-native/README.md) | Original Linux measurements on a single c7i.2xlarge, 4,320 batches |
| [v0.1.0 arithmetic check](rc1/antt.txt) | Standalone checker, 38 declarations with no holes and four rejected changes |
| [Original aggregate gate](split-ready.txt) | Historical macOS correctness and proof run |
| [Earlier low-memory failure](split-bazel.txt) | A 7 GiB experiment lost a proof worker and produced no verified executable |
| [Emulated rehearsal](split-bench-c3/README.md) | Protocol checks only, including the original 77-file input list |
| [Upstream fixture](split-upstream.txt) | Isolated upstream tests and the reason for separate build caches |
| [Historical records](history/) | Earlier Rust, runtime and proof logs retained for traceability |

The frozen source is identified by SHA-256
`439fad4703cbde0167ee40374c5b227a1b8eff09abd091b203729b7c32e64dc7`.
Its 77-file manifest has SHA-256
`d1dd5900f908579220402e55206d69137fcbca91f928b56c5ddc434efe4b5318`.
Both native runs predate the additional arithmetic declarations, new
CLI entry points and CI. The measured Rust and Rattle kernel sources,
workload lock and measurement driver are unchanged. Release v0.1.0 has its own
manifest. Do not run historical source manifests against a newer checkout.
Earlier rehearsal notes refer to internal milestones. Some intermediate
records remain with the maintainers.

When the original Git history is available, reproduce the exact source tar
from the frozen tree in an empty directory. The output is a deterministic
benchmark input package. The complete release archive also includes the
compact audit data and community documentation.

```sh
set -eu
root=$(mktemp -d)
git archive -o "$root/checkpoint.tar" 32bb634fd1e6729c24e7e93917cbef8b98f06f73
mkdir "$root/frozen"
tar -xf "$root/checkpoint.tar" -C "$root/frozen"
manifest="$PWD/spec/evidence/split-bench-native/inputs.sha256"
(cd "$root/frozen" && shasum -a 256 -c "$manifest" && python3 -B reference/freeze_split.py ../source.tar)
(cd "$root" && echo '439fad4703cbde0167ee40374c5b227a1b8eff09abd091b203729b7c32e64dc7  source.tar' | shasum -a 256 -c -)
```
