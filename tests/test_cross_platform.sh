#!/usr/bin/env bash
# Cross-platform test for v1.16.0 commands

set -u

WFCTL="$(cd "$(dirname "$0")/.." && pwd)/skills/grill-then-implement/scripts/wfctl.sh"

echo "=== Platform: $(uname -s) $(uname -r) ==="
echo "=== Bash: $BASH_VERSION ==="
echo ""

echo "=== Test 1: verify-deploy runs ==="
TMPDIR=$(mktemp -d)
mkdir -p "$TMPDIR/.git"
bash "$WFCTL" verify-deploy "$TMPDIR" 2>&1 | grep -q "Acceptance window" && echo "✅ verify-deploy works" || echo "❌ verify-deploy failed"
rm -rf "$TMPDIR"

echo ""
echo "=== Test 2: archive fails on missing directory ==="
bash "$WFCTL" archive /nonexistent test-slug 2>&1 | grep -q "Directory not found" && echo "✅ archive error handling works" || echo "❌ archive error handling failed"

echo ""
echo "=== Test 3: audit-hooks runs ==="
TMPDIR=$(mktemp -d)
mkdir -p "$TMPDIR/tools"
echo "def test(): pass" > "$TMPDIR/tools/test.py"
bash "$WFCTL" audit-hooks "$TMPDIR" 2>&1 | grep -q "audit-hooks" && echo "✅ audit-hooks works" || echo "❌ audit-hooks failed"
rm -rf "$TMPDIR"

echo ""
echo "=== Cross-platform test complete ==="
