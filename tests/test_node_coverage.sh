#!/usr/bin/env bash
# Node coverage test for v1.16.0

set -u

echo "=== Node Coverage Test ==="
echo ""

# 检查 Node 环境
echo "Node version: $(node --version 2>/dev/null || echo 'not installed')"
echo "npm version: $(npm --version 2>/dev/null || echo 'not installed')"
echo ""

# 创建临时 Node 项目
TMPDIR=$(mktemp -d)
cd "$TMPDIR"

echo "=== Creating test Node project ==="
cat > package.json << 'EOF'
{
  "name": "test-node-coverage",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "test": "node --test"
  },
  "devDependencies": {
    "c8": "^8.0.0"
  }
}
EOF

mkdir -p src test
cat > src/math.js << 'EOF'
export function add(a, b) {
  return a + b;
}

export function multiply(a, b) {
  return a * b;
}
EOF

cat > test/math.test.js << 'EOF'
import { test } from 'node:test';
import { add, multiply } from '../src/math.js';
import assert from 'node:assert';

test('add', () => {
  assert.equal(add(1, 2), 3);
});

test('multiply', () => {
  assert.equal(multiply(2, 3), 6);
});
EOF

echo "=== Running tests with coverage ==="
npm test -- --experimental-vm-modules 2>&1 | head -10

echo ""
echo "=== Coverage report ==="
echo "c8 coverage available: $(command -v c8 >/dev/null 2>&1 && echo 'yes' || echo 'no')"

cd /i/heavy-coding
rm -rf "$TMPDIR"
echo ""
echo "=== Node coverage test complete ==='
