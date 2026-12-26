#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
umask 022
py=${PYTHON:-python3}
export PYTHON="$py"
"$py" -B reference/prepare_split_tools.py
cargo fetch --locked
rustup target add x86_64-unknown-linux-musl
cargo fetch --locked --target x86_64-unknown-linux-musl
RUSTUP_HOME="$PWD/target/upstream/rustup" rustup toolchain install 1.100.1 --profile minimal --no-self-update
./scripts/verify_upstream.sh --fetch
cargo +1.99.1 build --manifest-path target/split-proof-16/upstream/antt/Cargo.toml --release --locked -p antt
image=python@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7
if ! docker image inspect "$image" >/dev/null 2>&1; then
  docker pull --platform linux/amd64 "$image"
fi
if ! docker image inspect oms-split-bazel:bookworm >/dev/null 2>&1; then
  printf '%s\n' "FROM $image" 'RUN apt-get update && apt-get install -y --no-install-recommends gcc g++' |
    docker build --platform=linux/amd64 -t oms-split-bazel:bookworm -
else
  echo "Reusing the local oms-split-bazel:bookworm build image"
fi
volume=$("$py" -B -c 'from reference.split_environment import bazel_volume; print(bazel_volume())')
if ! docker volume inspect "$volume" >/dev/null 2>&1; then
  docker volume create --label rattle-oms.split=proof "$volume"
  docker run --pull=never --rm --network=none --platform=linux/amd64 --cap-drop=ALL \
    --cap-add=CHOWN --security-opt=no-new-privileges -v "$volume:/store" \
    --entrypoint=/bin/sh oms-split-bazel:bookworm -ec 'chown 65534:65534 /store'
elif [[ $(docker volume inspect "$volume" --format '{{index .Labels "rattle-oms.split"}}') != proof ]]; then
  echo "Existing unlabelled volume. Export a new SPLIT_BAZEL_VOLUME=oms-split-<unique-name>." >&2
  exit 2
fi
./scripts/verify_rattle_docker.sh analyze
./scripts/verify_split_ready.sh --preflight
