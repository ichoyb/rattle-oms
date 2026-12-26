# Reproducing the SPLIT checks

Start in the repository root. Use `./scripts/verify_split.sh` for the small
Rust plus Python check. For the [four-stage comparison](evidence/split-ready.txt)
use the following after setup.

```sh
./scripts/verify_split.sh --all-local
```

Public downloads are for setup. No account, exchange, private dataset or cloud
instance is used. The runtime container is isolated because it executes an
unproved program. No timings from this experiment are benchmarks. All checks
propagate unexpected failures, including missing tools.

## Release workflow

For the compact report, `make audit` needs only Python 3.9+ and Make.
`make quick` also requires Bash and rustc. Run `make doctor` for the Rust
test prerequisites, then `make fetch` to prepare Cargo and `make test` for
the offline suite. `make ci` runs fetch, test and audit. The hosted workflow
does not run a proof or a native benchmark.

For full verification, start with a clean checkout and a running Docker
daemon. Use Rust 1.99.1 via rustup, Clippy, GCC or Clang with C++ support,
Git, curl, tar and lld on Linux. Select a fresh, project-specific Docker
volume, keeping its name exported in each shell that uses these commands.

```sh
export SPLIT_BAZEL_VOLUME=oms-split-review-01
make doctor-proof
make prepare
make arithmetic
make verify
```

`make prepare` is network-enabled. It installs the musl target for the active
toolchain, prepares an isolated upstream Rust 1.100.1 under
`target/upstream/rustup`, fetches locked Cargo dependencies, builds AnTT,
runs the upstream fixture and analyzes the Bazel targets. The [archive
preparer](../reference/prepare_split_tools.py) downloads missing archives and
checks their SHA-256 before extraction. Existing source trees and container
images must be trusted. Use a new checkout if a partial installation was
interrupted. It reuses a local `oms-split-bazel:bookworm` image if present
and will only reuse volumes bearing its own project label. For an older
manually created volume, use a new name for setup or follow the manual
procedure below. No step changes Docker Desktop memory settings.

`make arithmetic` checks the independent theorems without Docker once the
checker is installed. `make verify` runs the full correctness gate, including
standalone AnTT and the Rattle proofs. Preserve the run directory and check
the final success line. `make rehearse` also exercises the proved O3 target
in a container. Only `make benchmark CPU=N` runs native host measurements,
after selecting a CPU as described in the [protocol](SPLIT_BENCHMARK.md).
Use the full release checkout for `make audit`. A benchmark-only tar excludes
the historical native data.

## Full local acceptance

The following manual procedure is an alternative to the automated setup above.

Use Bash, Python 3.9+, a recent stable Rust toolchain with 2024 edition support,
Rustup, Git, curl, tar, `shasum` and Docker with Linux amd64 support. The
[recorded run](evidence/split-ready.txt) used a Darwin arm64 host, an x86-64
Linux container and an unofficial pinned Rattle compiler. An x86-64-v3 Linux
host can run the same container directly. Confirm AVX2 support in the guest.
Use lld for the Linux upstream build. No provisioning commands are required.

1. Complete the [Docker preparation](#docker-preparation) below, including the
   pinned archives, compiler, Bazel, build image and a dedicated volume.
2. Run the following in the same shell from the project root. This is the
   network-enabled preparation phase. Keep the Rattle checkout intact.

```sh
set -eu
cargo fetch --locked
rustup toolchain install 1.100.1 --profile minimal --no-self-update
./scripts/verify_upstream.sh --fetch
export ANTT_ROOT="$PWD/target/split-proof-16/upstream/antt"
cargo +stable build --manifest-path "$ANTT_ROOT/Cargo.toml" --release --locked -p antt
docker pull --platform linux/amd64 python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7
./scripts/verify_rattle_docker.sh analyze
```

3. An explicit `ANTT_ROOT` takes precedence. Otherwise both gates discover the
   checker and libraries under `target/split-proof-16/upstream/antt`, then
   `target/split-tools/antt` or `../rattle/antt`. Run the complete offline check.

```sh
set -e
./scripts/verify_split_ready.sh --preflight
./scripts/verify_split_ready.sh
```

Preflight checks the two public archives, Linux Bazel, compiler, upstream
rules file and NautilusTrader archive against fixed hashes. It records the
local AnTT hash, tool versions, Docker resources and images. It probes the
actual runtime platform and AVX2 in both images. A preflight success alone
does not check any program theorem. Keep the extracted dependencies trusted.
The checks do not attest every file in the toolchain.

Each full run uses a new `target/split-ready/run.*/` directory with
`inputs.sha256`, `run.log`, `split.bin` and `verified/` artifacts.
Only use the results if the command exits zero and reports the final
source recheck. Cargo uses its local cache. Both runtime and proof execution
disable container networking. The aggregate command starts no cloud service.

The Rust-only [replay check](../scripts/verify_split_replay.sh) is also in CI.
The aggregate gate passes the same file to the [Rattle replay driver](../rattle/split_replay/src/main.rt)
and [Python verifier](../reference/verify_replay.py). The file has a fixed
SHA-256 and uses the [tag-13 profile](SPECIFICATION.md#34-split-only-replay-profile).
The first two orders use a display quantity of 3 with the frozen instrument
minimum of 1. This recreates the 3–4 bounds of the small example. Both
variants must reproduce the pinned digests and accumulator. The Rattle trace
is checked byte for byte. The 14 malformed inputs cover short header, magic,
stream kind, both reserved regions, overflow, empty input, truncation,
trailing data, time reversal, tag and all three enum fields.

For another machine, record the CPU model, OS, available memory, image IDs
and whether execution was emulated. Keep the verified ELF and its verdict
together. The one-warmup, three-repetition runs are correctness smoke tests.
The Rust harness processes decoded records and folds its extra module state
after timing. Rattle starts with typed requests and reports a step accumulator.
The [separate benchmark protocol](SPLIT_BENCHMARK.md) uses a matched
SPLIT-only timing boundary and an additional proved O3 target.

## Upstream comparison

The [runner](../reference/verify_upstream.py) pins
[NautilusTrader bfa6e545](https://github.com/nautechsystems/nautilus_trader/tree/bfa6e5455c894e4245c638418c55aa827bfc5635)
by revision and archive SHA-256. Use Rustup with the upstream toolchain,
Cargo, curl and tar. On Linux the upstream Cargo settings also need lld.

```sh
rustup toolchain install 1.100.1 --profile minimal --no-self-update
./scripts/verify_upstream.sh --fetch
./scripts/verify_upstream.sh
```

The first run permits public downloads. Subsequent runs use the cached archive
in `target/upstream` and offline Cargo. `--archive PATH` selects a local copy
with the same hash. A separate Rustup home at `target/upstream/rustup` is also
supported for the upstream subprocess. In the recorded run the host used
Rust 1.99.1 and the upstream fixture used 1.100.1.

The runner extracts into a fresh temporary tree, appends one
[test adapter](../reference/upstream_probe.rs) to the upstream
[integration fixture](https://github.com/nautechsystems/nautilus_trader/blob/bfa6e5455c894e4245c638418c55aa827bfc5635/crates/trading/tests/integration/split.rs)
and runs only `split::oms_split_probe`. It leaves production source unchanged.
The upstream implementation stays in the external build tree. The test
observes quantities in submission order via an in-memory message bus.
A rejection needs zero submissions, a denied state and the corresponding
event. Row count and IDs must match. A missing test cannot pass.

For an independent check of the unmodified test suite, unpack the same pinned
archive in a fresh temporary directory and run the following at its root.
Use a separate Cargo target directory so that an instrumented test binary
cannot be reused for the pristine run.

```sh
CARGO_TARGET_DIR="$(mktemp -d)" CARGO_PROFILE_TEST_DEBUG=0 CARGO_BUILD_JOBS=4 \
  cargo test --quiet --locked --offline -p nautilus-trading --test integration split:: -- --test-threads=1
```

[Native suite output](evidence/split-upstream.txt) tests upstream behavior
only. Those tests are separate from our differential cases.

The subset contains all 756 small-grid orders and ten named vectors selected
by the runner. Three named inputs recur in the grid, giving 763 distinct requests. It compares the local Rust planner with both the
Python oracle and the pinned native algorithm. The fixed fixture uses integer
steps, no display quantity, and Limit or Market orders. It does not establish
agreement on decimal precision, lifecycle, venue-specific rules, notional
checks, or denial reasons.

| Case | Local §2.2 | Native upstream |
|---|---|---|
| 10 lots, bounds 3–4 | 4, 3, 3 | 4, 3, 3 |
| 11 lots, bounds 3–4 | 4, 4, 3 | 4, 4, 3 |
| 17 lots, both caps absent | 17 | Denied with `set max_child_qty` |

The last row is an explicit regression check. Either losing this discrepancy
or observing any other one fails the run pending a review of the specification.

## AnTT and Rattle runtime

Use a full [Rattle source checkout](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56)
beside this repository. The nested `rattle/` folder is the Bazel module.
Keep the source symlinks, including `antt/third_party`.

```sh
set -e
git clone --no-checkout https://github.com/anthropics/rattle.git ../rattle
git -C ../rattle checkout --detach 3237c1496bb7566637d2bacf51c67d8c984d4e56
export ANTT_ROOT="$(cd ../rattle/antt && pwd)"
export RATTLE_ROOT="$(cd ../rattle/rattle && pwd)"
cargo +stable build --manifest-path "$ANTT_ROOT/Cargo.toml" --release --locked -p antt
./scripts/verify_antt.sh
```

The recorded standalone checker was built with stable Rust 1.99.1 on
Darwin arm64 from the [pinned archive](https://codeload.github.com/anthropics/rattle/tar.gz/3237c1496bb7566637d2bacf51c67d8c984d4e56)
(SHA-256 `4e5d430bc3da0ac290af65d97899923e08cb2941e95258d198666c8b752446f0`). The full upstream bootstrap uses its own pinned nightly.
The [AnTT check](../scripts/verify_antt.sh) creates a temporary project,
mounts the upstream standard and native libraries, enables native naturals
and runs `antt check --no-cache src`. Its second run must reject exactly
the expected false equality. See [what was proved](SPLIT_CONSERVATION.md#checked-arithmetic).

For runtime tests supply an x86-64 Linux Rattle compiler matching that
revision. Build from source using the [upstream bootstrap](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md)
or explicitly opt into the unofficial build below. The recorded runtime
used this [third-party release](https://github.com/Abreto/rattle-prebuilt/releases/tag/build-3237c1496).
Hashes identify the files and do not establish compiler correctness.

```sh
set -e
mkdir -p target/split-tools/prebuilt
curl -fsSL https://github.com/Abreto/rattle-prebuilt/releases/download/build-3237c1496/rattle-3237c1496-x86_64-linux.tar.gz -o target/split-tools/compiler.tar.gz
echo "5839afeabfed76712ef7ad3cb74ba0469b19f2681ea384dd570c9beedfcd43fc  target/split-tools/compiler.tar.gz" | shasum -a 256 -c -
tar -xzf target/split-tools/compiler.tar.gz -C target/split-tools/prebuilt
export RATTLE_COMPILER="$PWD/target/split-tools/prebuilt/rattle"
echo "f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0  $RATTLE_COMPILER" | shasum -a 256 -c -
docker pull --platform linux/amd64 python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7
./scripts/verify_rattle_runtime.sh
```

Keep the compiler's notices
beside it. The local scripts also recognize caches under `target/split-tools/{antt,rattle}`
when no roots are exported. These caches stay outside version control.

The [driver](../rattle/runtime/src/main.rt) receives original quantity fields,
including flags distinguishing missing caps from explicit zero. The [runner](../reference/rattle_runtime.py)
compiles the same [SPLIT source](../rattle/src/split.rt) that the Bazel library
targets. Rust and Rattle each face the same Python expectations, with the corpus
hash computed over the case name, ordered fields and reply. The five mutations
use temporary copies. Every mutant must compile and return the expected faulty
answer. The binary test transport is separate from ROMS0001.

## Rattle proof builds

[Recorded checks and counterexamples](evidence/split-ready.txt) cover the
[generic loop](../rattle/src/split.rt) and the separate
[three-slice specialization](../rattle/split3/src/main.rt), plus the
[generic replay driver](../rattle/split_replay/src/main.rt). All use Bazel
9.3.1, Rattle `3237c1496`, the upstream proof rules and
`--define checked=off`. This setting requests checks of the logic and
library. Bazel can reuse previous successful actions in the same cache.
No precomputed release proofs were supplied. The compiler was the unofficial
prebuilt described above. The compiler itself was not independently verified.

### Native Linux

Use a Linux x86-64-v3 environment with AVX2 and a full Rattle checkout.
Put the bootstrapped compiler in `$RATTLE_ROOT/build/rattle`. The
runtime-only `RATTLE_COMPILER` variable does not affect Bazel. The setup
command may fetch public dependencies. All proof commands use `--nofetch`.

```sh
set -e
./scripts/verify_rattle_proof.sh analyze
./scripts/verify_rattle_proof.sh split3
./scripts/verify_rattle_proof.sh kernel
./scripts/verify_rattle_proof.sh replay
./scripts/verify_rattle_proof.sh negative
./scripts/verify_rattle_proof.sh kernel-negative
```

- `split3` checks the executable, compares it with the verdict using `cmp`,
  prints both hashes, requires no additional axioms list, and checks the
  printed result for 10. The [target](../rattle/split3/BUILD.bazel) has
  optimization fallback disabled.
- `kernel` builds the [proved library](../rattle/split_kernel/BUILD.bazel)
  and reports SHA-256 for the nonempty `.theorem` and `.typing` files.
  A library has no executable verdict.
- `replay` checks a second ELF and verdict, then compares its trace and
  negative cases with the frozen stream oracle. The host checker is Python 3.
- `kernel-negative` expects both FOK and short-buffer proof failures in a
  temporary package. The original implementation stays unchanged.
- `negative` creates a temporary sibling package under `rattle/`. It
  expects Bazel exit 1 and the specific failed sum for 10 with fields
  4, 4, 3. Missing tools, unrelated errors or a successful build fail
  the check. Diagnostic matching is tied to the pinned checker.

### Docker preparation

See [resource overrides](SPLIT_BENCHMARK.md#preparation) for the current
proof container limits. The original run used Linux amd64 emulation, a Docker VM configured for
16 GiB and an 8-CPU, 13 GiB container. The [earlier 7 GiB run](evidence/split-bazel.txt)
was killed in the upstream core proof. These observations do not establish
a minimum memory requirement. The script leaves Docker Desktop settings alone.
This procedure uses a prebuilt compiler and does not measure a source bootstrap.

Start in a clean checkout. The following setup uses the same public archives
and hashes. Keep the notices with the compiler. If building Rattle from
source, use the full pinned checkout in place of the extracted tree and
follow the upstream bootstrap instructions.

```sh
set -eu
tools=target/split-tools/downloads
source_tree=target/split-proof-16/upstream
mkdir -p "$tools" "$source_tree"
curl -fsSL https://codeload.github.com/anthropics/rattle/tar.gz/3237c1496bb7566637d2bacf51c67d8c984d4e56 -o "$tools/rattle-src.tar.gz"
curl -fsSL https://github.com/Abreto/rattle-prebuilt/releases/download/build-3237c1496/rattle-3237c1496-x86_64-linux.tar.gz -o "$tools/compiler.tar.gz"
curl -fsSL https://releases.bazel.build/9.3.1/release/bazel-9.3.1-linux-x86_64 -o "$tools/bazel-9.3.1-linux-x86_64"
(cd "$tools" && shasum -a 256 -c - <<'HASHES'
4e5d430bc3da0ac290af65d97899923e08cb2941e95258d198666c8b752446f0  rattle-src.tar.gz
5839afeabfed76712ef7ad3cb74ba0469b19f2681ea384dd570c9beedfcd43fc  compiler.tar.gz
7f775b54bbec487efaf0f49ccda1d2ed02cd34f582edfdd6aeeec76e39ef585c  bazel-9.3.1-linux-x86_64
HASHES
)
chmod +x "$tools/bazel-9.3.1-linux-x86_64"
tar -xzf "$tools/rattle-src.tar.gz" --strip-components=1 -C "$source_tree"
mkdir -p "$source_tree/rattle/build"
tar -xzf "$tools/compiler.tar.gz" -C "$source_tree/rattle/build"
echo "f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0  $source_tree/rattle/build/rattle" | shasum -a 256 -c -
```

Create the amd64 build image and initialize a fresh, dedicated Bazel cache
once. Use an unused volume name as shown. The apt packages come from the
base distribution at image build time, so independent image IDs can differ.

```sh
set -eu
printf '%s\n' 'FROM python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7' \
  'RUN apt-get update && apt-get install -y --no-install-recommends gcc g++' | \
  docker build --platform=linux/amd64 -t oms-split-bazel:bookworm -
if docker volume inspect oms-split-proof16 >/dev/null 2>&1; then
  echo "Cache exists. Confirm it belongs to this project before reuse." >&2
else
  docker volume create oms-split-proof16
  docker run --pull=never --rm --network=none --platform=linux/amd64 --cap-drop=ALL \
    --cap-add=CHOWN --security-opt=no-new-privileges -v oms-split-proof16:/store \
    --entrypoint=/bin/sh oms-split-bazel:bookworm -ec 'chown 65534:65534 /store'
fi
```

Run the [Docker driver](../scripts/verify_rattle_docker.sh). Analysis can
download public dependencies. The second command runs with `--network=none`
and uses a temporary writable copy of the read-only project files. It prints
the input hashes, proof outcomes, expected counterexamples and cgroup counters.

```sh
./scripts/verify_rattle_docker.sh analyze
./scripts/verify_rattle_docker.sh
```

The repeated run can use the second command alone with a populated cache.
See [scope and derivation](SPLIT_CONSERVATION.md#how-the-loop-proof-works).
None of the Rattle targets include the OMS replay stub, risk, throttling or TWAP.
