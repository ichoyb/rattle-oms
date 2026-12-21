#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SAFE_TARGET="$ROOT/target/safe"
UNSAFE_TARGET="$ROOT/target/unsafe"

echo "==> 1. Running Safe Rust tests"
cargo test --workspace --target-dir "$SAFE_TARGET"

echo "==> 2. Running Unsafe-Unchecked Rust tests"
cargo test --workspace --features oms-core/unsafe-unchecked --target-dir "$UNSAFE_TARGET"

echo "==> 3. Running Clippy (Safe & Unsafe)"
cargo clippy --workspace --all-targets --target-dir "$SAFE_TARGET" -- -D warnings
cargo clippy --workspace --all-targets --features oms-core/unsafe-unchecked --target-dir "$UNSAFE_TARGET" -- -D warnings

echo "==> 4. Building isolated release binaries (Safe & Unsafe)"
cargo build --release -p oms-cli --target-dir "$SAFE_TARGET"
cargo build --release -p oms-cli --features unsafe-unchecked --target-dir "$UNSAFE_TARGET"

SAFE_BIN="$SAFE_TARGET/release/oms-cli"
UNSAFE_BIN="$UNSAFE_TARGET/release/oms-cli"

WORK_DIR="$ROOT/workloads"
echo "==> 5. Generating deterministic binary workloads"
"$SAFE_BIN" generate --out-dir "$WORK_DIR"

echo "==> 6. Verifying 100% Safe vs Unsafe digest parity (with explicit variant assertions)"
for f in 01_risk_stream.bin 02_slicing_storm.bin 03_stress_attack.bin; do
    SAFE_OUT=$("$SAFE_BIN" verify --input "$WORK_DIR/$f")
    UNSAFE_OUT=$("$UNSAFE_BIN" verify --input "$WORK_DIR/$f")

    SAFE_VAR=$(echo "$SAFE_OUT" | grep '^variant=')
    UNSAFE_VAR=$(echo "$UNSAFE_OUT" | grep '^variant=')
    if [[ "$SAFE_VAR" != "variant=rust-safe" ]]; then
        echo "FATAL: expected variant=rust-safe, got: $SAFE_VAR"
        exit 1
    fi
    if [[ "$UNSAFE_VAR" != "variant=rust-unsafe-unchecked" ]]; then
        echo "FATAL: expected variant=rust-unsafe-unchecked, got: $UNSAFE_VAR"
        exit 1
    fi

    SAFE_CORE=$(echo "$SAFE_OUT" | grep -v '^variant=')
    UNSAFE_CORE=$(echo "$UNSAFE_OUT" | grep -v '^variant=')
    if [[ "$SAFE_CORE" != "$UNSAFE_CORE" ]]; then
        echo "MISMATCH on $f!"
        diff -u <(echo "$SAFE_CORE") <(echo "$UNSAFE_CORE")
        exit 1
    fi
    echo "  [OK] $f parity verified ($SAFE_VAR == $UNSAFE_VAR)"
    echo "$SAFE_OUT" | grep -E '^(kind|accepted|decision_digest|output_digest|final_state_digest|expected_acc)='
done

echo "==> 7. Running local benchmark smoke comparison (Safe vs Unsafe)"
for f in 01_risk_stream.bin 02_slicing_storm.bin 03_stress_attack.bin; do
    "$SAFE_BIN" bench --input "$WORK_DIR/$f" --warmup 1 --iters 5
    "$UNSAFE_BIN" bench --input "$WORK_DIR/$f" --warmup 1 --iters 5
done
