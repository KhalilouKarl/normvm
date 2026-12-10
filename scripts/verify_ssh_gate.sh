#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COUNT=0

for gdir in "$ROOT"/clusters/*/*/gates; do
  [ -f "$gdir/HG1.payload.txt" ] || continue
  ssh-keygen -Y verify \
    -f "$gdir/allowed_signers" \
    -I normvm-reviewer@normvm.org \
    -n normvm-hg1 \
    -s "$gdir/HG1.payload.sig" < "$gdir/HG1.payload.txt" >/dev/null
  COUNT=$((COUNT + 1))
done

if [ "$COUNT" -lt 3 ]; then
  echo "SSH_GATE_FAIL: expected >= 3 signed HG1 gates, found $COUNT" >&2
  exit 1
fi

# Negative tamper check: 1-byte payload corruption MUST fail verification
FIRST_GATE="$(find "$ROOT/clusters" -maxdepth 3 -type d -name gates | sort | head -n 1)"
TMP_TAMPER="$(mktemp)"
python3 -c "import sys, pathlib; p = pathlib.Path(sys.argv[1]).read_bytes(); pathlib.Path(sys.argv[2]).write_bytes(p[:-2] + b'X\n')" \
  "$FIRST_GATE/HG1.payload.txt" "$TMP_TAMPER"
if ssh-keygen -Y verify \
  -f "$FIRST_GATE/allowed_signers" \
  -I normvm-reviewer@normvm.org \
  -n normvm-hg1 \
  -s "$FIRST_GATE/HG1.payload.sig" < "$TMP_TAMPER" >/dev/null 2>&1; then
  rm -f "$TMP_TAMPER"
  echo "SSH_GATE_FAIL: tampered payload unexpectedly verified" >&2
  exit 1
fi
rm -f "$TMP_TAMPER"

echo "SSH_GATE_PASS verified_gates=$COUNT tamper_rejected=1"
