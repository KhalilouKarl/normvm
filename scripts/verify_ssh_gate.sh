#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TRUSTED_SIGNERS="$ROOT/NormCore/allowed_signers"

if [ ! -f "$TRUSTED_SIGNERS" ]; then
  echo "SSH_GATE_FAIL: missing trusted immutable signer registry $TRUSTED_SIGNERS" >&2
  exit 1
fi

# Security invariant: untrusted cluster directories MUST NEVER ship their own allowed_signers
LOCAL_SIGNERS="$(find "$ROOT/clusters" -type f -name 'allowed_signers' 2>/dev/null || true)"
if [ -n "$LOCAL_SIGNERS" ]; then
  echo "SSH_GATE_FAIL: forbidden PR-writable allowed_signers inside clusters/:" >&2
  echo "$LOCAL_SIGNERS" >&2
  exit 1
fi

COUNT=0
for gdir in "$ROOT"/clusters/*/*/gates; do
  [ -f "$gdir/HG1.payload.txt" ] || continue
  ssh-keygen -Y verify \
    -f "$TRUSTED_SIGNERS" \
    -I normvm-reviewer@normvm.org \
    -n normvm-hg1 \
    -s "$gdir/HG1.payload.sig" < "$gdir/HG1.payload.txt" >/dev/null
  COUNT=$((COUNT + 1))
done

if [ "$COUNT" -lt 3 ]; then
  echo "SSH_GATE_FAIL: expected >= 3 signed HG1 gates, found $COUNT" >&2
  exit 1
fi

# Negative tamper check 1: 1-byte payload corruption MUST fail verification
FIRST_GATE="$(find "$ROOT/clusters" -maxdepth 3 -type d -name gates | sort | head -n 1)"
TMP_TAMPER="$(mktemp)"
python3 -c "import sys, pathlib; p = pathlib.Path(sys.argv[1]).read_bytes(); pathlib.Path(sys.argv[2]).write_bytes(p[:-2] + b'X\n')" \
  "$FIRST_GATE/HG1.payload.txt" "$TMP_TAMPER"
if ssh-keygen -Y verify \
  -f "$TRUSTED_SIGNERS" \
  -I normvm-reviewer@normvm.org \
  -n normvm-hg1 \
  -s "$FIRST_GATE/HG1.payload.sig" < "$TMP_TAMPER" >/dev/null 2>&1; then
  rm -f "$TMP_TAMPER"
  echo "SSH_GATE_FAIL: tampered payload unexpectedly verified" >&2
  exit 1
fi
rm -f "$TMP_TAMPER"

# Negative tamper check 2: rogue local allowed_signers under clusters/ MUST be rejected
TMP_ROGUE_DIR="$FIRST_GATE/.rogue_signer_test"
mkdir -p "$TMP_ROGUE_DIR"
cp "$TRUSTED_SIGNERS" "$TMP_ROGUE_DIR/allowed_signers"
FOUND_ROGUE="$(find "$ROOT/clusters" -type f -name 'allowed_signers' 2>/dev/null || true)"
rm -rf "$TMP_ROGUE_DIR"
if [ -z "$FOUND_ROGUE" ]; then
  echo "SSH_GATE_FAIL: rogue allowed_signers detection selftest failed" >&2
  exit 1
fi

echo "SSH_GATE_PASS verified_gates=$COUNT trusted_signers=NormCore/allowed_signers tamper_rejected=1 rogue_local_signers=blocked"
