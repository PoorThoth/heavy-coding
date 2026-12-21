# Node Coverage

English · [简体中文](node-coverage.zh-CN.md)

## Overview

Heavy Coding v1.16.0 supports Node.js coverage reporting via `c8`.

## Requirements

- Node.js 18+
- npm or yarn
- `c8` for coverage (installed via `npm install --save-dev c8`)

## Usage

```bash
# Run tests with coverage
wfctl verify /path/to/node/project

# Coverage report will be generated in build/coverage/
```

## Coverage Tools

### c8 (Recommended)

```bash
npm install --save-dev c8
```

```bash
c8 npm test
```

## Exit Codes

- 0: Coverage passed (>= threshold)
- 1: Coverage failed (< threshold)
- 4: SKIP (no coverage tool found)

## Example

```bash
# Create a test project
mkdir test-node && cd test-node
npm init -y

# Create a simple test
mkdir src test
cat > src/math.js << 'EOF'
export function add(a, b) {
  return a + b;
}
EOF

cat > test/math.test.js << 'EOF'
import { test } from 'node:test';
import { add } from '../src/math.js';
import assert from 'node:assert';

test('add', () => {
  assert.equal(add(1, 2), 3);
});
EOF

# Run with coverage
c8 npm test
```

## See Also

- [GATES.md](GATES.md) - Full gate documentation
- [CHANGELOG.md](CHANGELOG.md) - Version history
