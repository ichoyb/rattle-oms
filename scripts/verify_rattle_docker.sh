#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Keep analysis (dependency resolution) separate from the offline proof runs.
mode=${1:-verify}
case "$mode" in
  analyze) network=bridge ;;
  verify|bench|diagnostic) network=none ;;
  *) echo "usage: $0 [analyze|verify|bench|diagnostic]" >&2; exit 2 ;;
esac

upstream="$PWD/target/split-proof-16/upstream"
bazel="$PWD/target/split-tools/downloads/bazel-9.3.1-linux-x86_64"
volume=$("${PYTHON:-python3}" -B -c 'from reference.split_environment import bazel_volume; print(bazel_volume())')
[[ -x "$bazel" && -x "$upstream/rattle/build/rattle" ]] ||
  { echo "Prepare Bazel and Rattle as in spec/SPLIT_REPRODUCTION.md" >&2; exit 2; }
limits=$("${PYTHON:-python3}" -B reference/split_environment.py)
read -r proof_cpus proof_memory <<< "$limits"
echo "Proof container limits: CPUs=$proof_cpus memory=$proof_memory network=$network"
docker volume inspect "$volume" >/dev/null
mkdir -p target/split-ready
result=${SPLIT_RESULT_DIR:-$(mktemp -d "$PWD/target/split-ready/proof.XXXXXXXX")}
stream=${SPLIT_STREAM:-"$result/split.bin"}
if [[ -z ${SPLIT_STREAM:-} ]]; then
  "${PYTHON:-python3}" -B reference/verify_replay.py --input "$stream" --generate
fi
[[ -f "$stream" && "$stream" == /* && -d "$result" ]] || exit 2
docker run --rm --network="$network" --env "MODE=$mode" --pull=never --platform=linux/amd64 --cap-drop=ALL --security-opt=no-new-privileges \
  --cpus "$proof_cpus" --memory "$proof_memory" --pids-limit 768 --user 65534:65534 --env HOME=/store --env SPLIT_BAZEL_CACHE=/store/user \
  --tmpfs /tree/rattle-oms:rw,exec,uid=65534,gid=65534,size=64m --workdir /tree/rattle-oms \
  -v "$bazel:/usr/local/bin/bazel:ro" \
  -v "$upstream:/tree/rattle:ro" -v "$PWD/rattle:/inputs/rattle:ro" \
  -v "$PWD/scripts/verify_rattle_proof.sh:/inputs/scripts/verify_rattle_proof.sh:ro" \
  -v "$PWD/reference:/inputs/reference:ro" -v "$stream:/inputs/split.bin:ro" \
  -e SPLIT_STREAM=/inputs/split.bin -v "$volume:/store:rw" --entrypoint /bin/bash oms-split-bazel:bookworm -ec '
    exec 3>&1
    exec 1>&2
    trap "cat /sys/fs/cgroup/memory.events /sys/fs/cgroup/memory.peak" EXIT
    echo "cgroup cpu.max $(cat /sys/fs/cgroup/cpu.max) memory.max $(cat /sys/fs/cgroup/memory.max)"
    cp -R /inputs/{rattle,scripts,reference} .
    uname -sm
    sha256sum /usr/local/bin/bazel /inputs/split.bin
    cd rattle
    sha256sum MODULE.bazel{,.lock} split3/{BUILD.bazel,src/main.rt,proofs/Lib.antt} src/split.rt specs/Split.antt \
      split_kernel/{BUILD.bazel,specs/Lib.antt,proofs/{Lib,Invariants}.antt} \
      split_replay/{BUILD.bazel,src/main.rt,proofs/Lib.antt} ../scripts/verify_rattle_proof.sh
    if [[ "$MODE" == analyze ]]; then
      ../scripts/verify_rattle_proof.sh analyze
    elif [[ "$MODE" == diagnostic ]]; then
      ../scripts/verify_rattle_proof.sh bench
      cp bazel-bin/split_replay/split_bench /tmp/proved-split-bench
      sed -i "/name = \"split_bench\"/,\$s/proved = True/proved = False/" split_replay/BUILD.bazel
      SPLIT_DISPOSABLE=yes ../scripts/verify_rattle_proof.sh diagnostic
    elif [[ "$MODE" == bench ]]; then
      ../scripts/verify_rattle_proof.sh kernel
      ../scripts/verify_rattle_proof.sh bench
      tar -C bazel-bin -cf - split_kernel/split_kernel.{theorem,typing} \
        split_replay/split_bench{,.theorem,.verdict} >&3
    else
      for mode in split3 kernel replay negative kernel-negative; do
        echo "$mode"
        ../scripts/verify_rattle_proof.sh "$mode"
      done
      tar -C bazel-bin -cf - split3/split3{,.theorem,.verdict} \
        split_kernel/split_kernel.{theorem,typing} split_replay/split_replay{,.theorem,.verdict} >&3
    fi
    bazel --ignore_all_rc_files --host_jvm_args=-Xmx820m --host_jvm_args=-XX:+UseSerialGC --output_user_root=/store/user shutdown' > "$result/artifacts.tar"
if [[ "$mode" == bench ]]; then
  mkdir "$result/optimized"
  tar -C "$result/optimized" -xf "$result/artifacts.tar"
  cmp "$result/optimized/split_replay/split_bench"{,.verdict}
  echo "O3 artifacts saved under $result/optimized"
elif [[ "$mode" == verify ]]; then
  mkdir "$result/verified"
  tar -C "$result/verified" -xf "$result/artifacts.tar"
  for name in split3 split_replay; do
    cmp "$result/verified/$name/$name" "$result/verified/$name/$name.verdict"
  done
  echo "Checked artifacts saved under $result/verified"
fi
