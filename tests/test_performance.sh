#!/usr/bin/env bash
# Performance test for wfctl verify

set -u

WFCTL="$(cd "$(dirname "$0")/.." && pwd)/skills/grill-then-implement/scripts/wfctl.sh"

echo "=== Performance test: wfctl verify with log persistence ==="
echo ""

# Create a simple test repo
TMPDIR=$(mktemp -d)
cd "$TMPDIR"
git init --initial-branch=main >/dev/null 2>&1
git config user.email "test@example.com"
git config user.name "Test"

# Create a simple test file
echo "def test(): pass" > test.py
git add . && git commit -m "init" >/dev/null 2>&1

echo "=== Running wfctl verify with timing ==="
time bash "$WFCTL" verify "$TMPDIR" 2>&1 | head -10

echo ""
echo "=== Check log files created ==="
ls -lh build/test_logs/ 2>/dev/null || echo "No log files found"

rm -rf "$TMPDIR"
echo ""
echo "=== Performance test complete ==="
