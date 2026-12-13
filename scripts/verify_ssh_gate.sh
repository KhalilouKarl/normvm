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

# Regression check 3: ./normvm check Gate 6 must pin NormCore/allowed_signers and fail closed
WORK_DIR="$(mktemp -d)"
cleanup_gate6_test() {
  rm -rf "$WORK_DIR"
}
trap cleanup_gate6_test EXIT

mkdir -p \
  "$WORK_DIR/bin" \
  "$WORK_DIR/NormCore" \
  "$WORK_DIR/scripts" \
  "$WORK_DIR/site" \
  "$WORK_DIR/crates/target/release" \
  "$WORK_DIR/keys"
cp "$ROOT/normvm" "$WORK_DIR/normvm"
chmod +x "$WORK_DIR/normvm"
cp "$TRUSTED_SIGNERS" "$WORK_DIR/NormCore/allowed_signers"

cat > "$WORK_DIR/bin/cargo" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$WORK_DIR/bin/cargo"

cat > "$WORK_DIR/crates/target/release/normvm-cli" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$WORK_DIR/crates/target/release/normvm-cli"

for stub in \
  lint_rdg_stberg.py \
  audit_lean.py \
  srcrefs.py \
  verify_mirror_seats.py \
  audit_tatbestand_semantic.py \
  verify_tatbestand.py \
  verify_site_csp.py; do
  printf 'import sys\nsys.exit(0)\n' > "$WORK_DIR/scripts/$stub"
done

TEST_REL="clusters/test/gate6_regression"
TEST_CLUSTER="$WORK_DIR/$TEST_REL"
mkdir -p "$TEST_CLUSTER/gates"
printf '# Test Cluster\n' > "$TEST_CLUSTER/literate.norm.md"

# 3a: Valid signature from NormCore/allowed_signers MUST pass
cp "$FIRST_GATE/HG1.payload.txt" "$TEST_CLUSTER/gates/HG1.payload.txt"
cp "$FIRST_GATE/HG1.payload.sig" "$TEST_CLUSTER/gates/HG1.payload.sig"
OUT_VALID="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"
if ! printf '%s\n' "$OUT_VALID" | grep -q "HG1_LAWYER_REVIEWED=verified ($TEST_REL)"; then
  echo "SSH_GATE_FAIL: ./normvm check failed to verify valid NormCore-signed cluster" >&2
  echo "$OUT_VALID" >&2
  exit 1
fi

# 3b: Cluster without HG1.payload.sig MUST report pending and pass
rm -f "$TEST_CLUSTER/gates/HG1.payload.sig" "$TEST_CLUSTER/gates/HG1.payload.txt"
OUT_PENDING="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"
if ! printf '%s\n' "$OUT_PENDING" | grep -q "HG1_LAWYER_REVIEWED=pending (verified-auto ready)"; then
  echo "SSH_GATE_FAIL: ./normvm check failed on unsigned cluster" >&2
  echo "$OUT_PENDING" >&2
  exit 1
fi

# 3c: Rogue gates/allowed_signers + self-signed HG1.payload.sig MUST fail
ssh-keygen -q -t ed25519 -N "" -C "untrusted-contributor@example.invalid" -f "$WORK_DIR/keys/untrusted_ed25519"
UNTRUSTED_PUBKEY="$(awk '{print $1 " " $2}' "$WORK_DIR/keys/untrusted_ed25519.pub")"
printf 'normvm-hg1-inert-marker\n' > "$TEST_CLUSTER/gates/HG1.payload.txt"
ssh-keygen -q -Y sign -f "$WORK_DIR/keys/untrusted_ed25519" -n normvm-hg1 "$TEST_CLUSTER/gates/HG1.payload.txt"
mv "$TEST_CLUSTER/gates/HG1.payload.txt.sig" "$TEST_CLUSTER/gates/HG1.payload.sig"
printf 'normvm-reviewer@normvm.org namespaces="normvm-hg1" %s untrusted-contributor@example.invalid\n' "$UNTRUSTED_PUBKEY" > "$TEST_CLUSTER/gates/allowed_signers"
if OUT_ROGUE="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"; then
  echo "SSH_GATE_FAIL: ./normvm check unexpectedly accepted rogue gates/allowed_signers" >&2
  echo "$OUT_ROGUE" >&2
  exit 1
fi
if printf '%s\n' "$OUT_ROGUE" | grep -q "HG1_LAWYER_REVIEWED=verified"; then
  echo "SSH_GATE_FAIL: ./normvm check printed verified for rogue cluster" >&2
  echo "$OUT_ROGUE" >&2
  exit 1
fi

# 3d: Untrusted signature without local allowed_signers MUST also fail
rm -f "$TEST_CLUSTER/gates/allowed_signers"
if OUT_UNTRUSTED="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"; then
  echo "SSH_GATE_FAIL: ./normvm check unexpectedly accepted untrusted signature" >&2
  echo "$OUT_UNTRUSTED" >&2
  exit 1
fi

# 3e: Nested allowed_signers inside cluster directory MUST fail even with valid sig
cp "$FIRST_GATE/HG1.payload.txt" "$TEST_CLUSTER/gates/HG1.payload.txt"
cp "$FIRST_GATE/HG1.payload.sig" "$TEST_CLUSTER/gates/HG1.payload.sig"
mkdir -p "$TEST_CLUSTER/nested/sub"
cp "$TRUSTED_SIGNERS" "$TEST_CLUSTER/nested/sub/allowed_signers"
if OUT_NESTED="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"; then
  echo "SSH_GATE_FAIL: ./normvm check unexpectedly allowed nested allowed_signers" >&2
  echo "$OUT_NESTED" >&2
  exit 1
fi
rm -rf "$TEST_CLUSTER/nested"

# 3f: HG1.payload.sig present without HG1.payload.txt MUST fail closed
rm -f "$TEST_CLUSTER/gates/HG1.payload.txt"
if OUT_NO_PAYLOAD="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"; then
  echo "SSH_GATE_FAIL: ./normvm check unexpectedly passed without HG1.payload.txt" >&2
  echo "$OUT_NO_PAYLOAD" >&2
  exit 1
fi

# 3g: Missing NormCore/allowed_signers MUST fail closed
cp "$FIRST_GATE/HG1.payload.txt" "$TEST_CLUSTER/gates/HG1.payload.txt"
rm -f "$WORK_DIR/NormCore/allowed_signers"
if OUT_NO_REGISTRY="$(PATH="$WORK_DIR/bin:$PATH" bash "$WORK_DIR/normvm" check "$TEST_REL" 2>&1)"; then
  echo "SSH_GATE_FAIL: ./normvm check unexpectedly passed without NormCore/allowed_signers" >&2
  echo "$OUT_NO_REGISTRY" >&2
  exit 1
fi

echo "SSH_GATE_PASS verified_gates=$COUNT trusted_signers=NormCore/allowed_signers tamper_rejected=1 rogue_local_signers=blocked normvm_gate6_regression=pass"
