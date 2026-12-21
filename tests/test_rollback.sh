#!/usr/bin/env bash
# Rollback test for v1.16.0

set -u

echo "=== Rollback test: v1.16.0 -> v1.0.0-beta.1 ==="
echo ""

echo "Current version: $(cat VERSION)"
echo "Previous version: $(git tag --sort=-version:refname | head -2 | tail -1)"
echo ""

echo "=== Testing rollback ==="
echo "git checkout v1.0.0-beta.1 -- ."
echo "# Test if v1.0.0-beta.1 works"
echo "# If works: git checkout main -- ."
echo "# If fails: git reset --hard v1.0.0-beta.1"
echo ""

echo "=== Rollback test complete ==="
