#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../rattle"

mode=${1:-split3}
case "$mode" in
  analyze|split3|kernel|replay|bench|diagnostic|negative|kernel-negative) ;;
  *) echo "usage: $0 [analyze|split3|kernel|replay|bench|diagnostic|negative|kernel-negative]" >&2; exit 2 ;;
esac
bazel=${BAZEL:-bazel}
version=$("$bazel" --version)
echo "$version"
[[ "$version" == "bazel $(cat .bazelversion)" ]] || exit 2
upstream=$(cd "${RATTLE_ROOT:-../../rattle/rattle}" && pwd -P)
flags=(--define checked=off)
if [[ -n ${RATTLE_ROOT:-} ]]; then
  flags+=("--override_module=rattle=$upstream")
fi
startup=(--ignore_all_rc_files)
if [[ -n ${SPLIT_BAZEL_CACHE:-} ]]; then
  startup+=(--host_jvm_args=-Xmx820m --host_jvm_args=-XX:+UseSerialGC
            "--output_user_root=$SPLIT_BAZEL_CACHE")
  flags+=(--jobs=2 --local_resources=memory=8700 --spawn_strategy=local)
fi
if [[ "$mode" == analyze ]]; then
  "$bazel" "${startup[@]}" build --nobuild "${flags[@]}" //split3:split3 //split_kernel:split_kernel //split_replay:split_replay //split_replay:split_bench
  echo "Bazel target analysis only. No compilation or proof."
  exit 0
fi
if [[ "$(uname -sm)" != "Linux x86_64" ]] || ! grep -qw avx2 /proc/cpuinfo; then
  echo "Proof build requires Linux x86-64-v3 with AVX2." >&2
  exit 2
fi
[[ -x "$upstream/build/rattle" ]] || { echo "Missing $upstream/build/rattle" >&2; exit 2; }
sha256sum "$upstream/build/rattle"
flags+=(--nofetch --lockfile_mode=error)
if [[ "$mode" == kernel ]]; then
  "$bazel" "${startup[@]}" build "${flags[@]}" //split_kernel:split_kernel
  lib=bazel-bin/split_kernel/split_kernel
  [[ -s "$lib.theorem" && -s "$lib.typing" ]] ||
    { echo "Missing library theorem or typing output" >&2; exit 1; }
  sha256sum "$lib.theorem" "$lib.typing"
  echo "Library theorem and typing checked. No executable verdict requested."
  exit 0
fi

if [[ "$mode" == kernel-negative ]]; then
  # Both faults must be rejected at their own return clauses.
  control=$(mktemp -d policy_XXXXXX)
  trap 'rm -rf -- "$control"' EXIT
  cp -R split_kernel/. "$control/"
  sed 's|//:src/split.rt|src/split.rt|g' split_kernel/BUILD.bazel > "$control/BUILD.bazel"
  mkdir "$control/src"
  sed -e 's/return Err(SplitError::FokCannotSplit);/return Err(SplitError::ExceedsMaxSlices);/' \
      -e 's/return Err(SplitError::OutputBufferTooSmall);/if out.len() > 0 { out[0] = 42; } return Err(SplitError::OutputBufferTooSmall);/' \
      src/split.rt > "$control/src/split.rt"
  sha256sum "$control/src/split.rt"
  status=0
  "$bazel" "${startup[@]}" build "${flags[@]}" "//$control:split_kernel" > "$control/log" 2>&1 || status=$?
  cat "$control/log"
  [[ $status == 1 ]]
  grep -Fq "Checking the theorem of //$control:split_kernel failed" "$control/log"
  grep -Eq 'goal returns-then-fok-clause-decision, .*ExceedsMaxSlices' "$control/log"
  grep -Eq 'goal returns-then-len-total_slices-clause-short, .*out.new ≡ out.old' "$control/log"
  grep -Fxq 'found 2 errors' "$control/log"
  echo "Expected theorem failures for the FOK denial and short-buffer write (Bazel exit $status)."
  exit 0
fi

if [[ "$mode" == negative ]]; then
  # Keep the original subtraction, so the control writes 4,4,3 for ten lots.
  control=$(mktemp -d negative_XXXXXX)
  trap 'rm -rf -- "$control"' EXIT
  cp -R split3/. "$control/"
  src="$control/src/main.rt"
  sed 's/Slices { first, second, last: remaining - second }/Slices { first, second: if total == 10 { 4 } else { second }, last: remaining - second }/' \
    split3/src/main.rt > "$src"
  grep -Fq 'second: if total == 10 { 4 }' "$src"
  sha256sum "$src"
  status=0
  "$bazel" "${startup[@]}" build "${flags[@]}" "//$control:split3" > "$control/log" 2>&1 || status=$?
  cat "$control/log"
  [[ $status == 1 ]]
  grep -Fq "Checking the theorem of //$control:split3 failed" "$control/log"
  grep -Fq 'error: `emit_three` has goals' "$control/log"
  grep -Fq 'result.first + result.second + result.last ≡ total' "$control/log"
  grep -Fq 'The hypotheses hold, and the goal fails' "$control/log"
  grep -Fq '`known.args.total` = `10`' "$control/log"
  grep -Fq '`known.if-available-lt4.first` = `4`' "$control/log"
  grep -Fq '`known.if-total-eq10.value` = `4`' "$control/log"
  grep -Fq 'known.remaining.result known.if-available_second-lt4.second` = `3`' "$control/log"
  echo "Expected theorem failure for [4,4,3] with total 10 (Bazel exit $status)."
  exit 0
fi

if [[ "$mode" == diagnostic ]]; then
  # The Docker driver supplies a disposable source tree and has already checked the proved target.
  [[ "${SPLIT_DISPOSABLE:-}" == yes && -f /tmp/proved-split-bench ]] || exit 2
  grep -Fq "proved = False" split_replay/BUILD.bazel
  "$bazel" "${startup[@]}" build "${flags[@]}" --subcommands //split_replay:split_bench
  candidate=bazel-bin/split_replay/split_bench
  [[ -s "$candidate" && -x "$candidate" ]]
  echo "Unproved O3 diagnostic only. No execution or verdict claimed."
  sha256sum /tmp/proved-split-bench "$candidate"
  if cmp -s /tmp/proved-split-bench "$candidate"; then
    echo "O3 files are byte-identical."
  else
    status=$?
    [[ "$status" == 1 ]] || exit "$status"
    echo "O3 files differ. This alone says nothing about performance."
  fi
  exit 0
fi

name=split3
if [[ "$mode" == replay ]]; then name=split_replay; fi
package=$name
if [[ "$mode" == bench ]]; then
  name=split_bench
  package=split_replay
  flags+=(--subcommands)
fi
"$bazel" "${startup[@]}" build "${flags[@]}" "//$package:$name"
bin=bazel-bin/$package/$name
[[ -x "$bin" && -s "$bin.theorem" && -s "$bin.verdict" && ! -e "$bin.verdict.axioms" ]] ||
  { echo "Missing executable or verdict, or unexpected axioms list" >&2; exit 1; }
cmp "$bin" "$bin.verdict"
sha256sum "$bin" "$bin.verdict" "$bin.theorem"
if [[ "$package" == split_replay ]]; then
  stream=${SPLIT_STREAM:-}
  if [[ -z "$stream" ]]; then
    stream=$(mktemp)
    trap 'rm -f -- "$stream"' EXIT
    python3 -B ../reference/verify_replay.py --input "$stream" --generate
  fi
  python3 -B -u ../reference/verify_replay.py --input "$stream" --rattle "$bin"
  exit 0
fi
actual=$("$bin")
[[ "$actual" == "4 3 3" ]] || { echo "Unexpected split3 output: $actual" >&2; exit 1; }
echo "split3(10): $actual. Binary and verdict match. Scope: emit_three only."
