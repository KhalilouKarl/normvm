#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v cargo >/dev/null 2>&1 && [ -d "/opt/cargo/bin" ]; then
  export PATH="/opt/cargo/bin:${PATH}"
fi

export PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1

RUN_WORKSPACE_TESTS=0
for arg in "$@"; do
  case "$arg" in
    --workspace-tests)
      RUN_WORKSPACE_TESTS=1
      ;;
    *)
      echo "Usage: $0 [--workspace-tests]" >&2
      exit 2
      ;;
  esac
done

cargo clippy --manifest-path crates/Cargo.toml --workspace --all-targets -- \
  -D clippy::float_arithmetic \
  -D clippy::float_cmp

cargo check --manifest-path crates/Cargo.toml --target wasm32-unknown-unknown \
  -p normvm-wasm \
  -p normvm-wasm-banger2 \
  -p normvm-wasm-banger3 \
  -p normvm-wasm-banger4 \
  -p normvm-wasm-cluster1 \
  -p normvm-wasm-cluster2 \
  -p normvm-wasm-cluster3

if [ "$RUN_WORKSPACE_TESTS" -eq 1 ]; then
  cargo test --release --workspace --manifest-path crates/Cargo.toml
fi

PY_TEST_OUT="$(cargo test --release --manifest-path crates/Cargo.toml -p normvm-py)"
echo "$PY_TEST_OUT"
if ! printf '%s\n' "$PY_TEST_OUT" | grep -Eq 'test result: ok\. [1-9][0-9]* passed;'; then
  echo "ERROR: expected non-zero passing unit tests in normvm-py" >&2
  exit 1
fi

echo "RUST_WASM_VERIFY_PASS"
