# Node Coverage

English · [简体中文](node-coverage.zh-CN.md)

## Overview

Heavy Coding v1.16.0 supports Node.js coverage reporting via `c8` or `jest`.

## Requirements

- Node.js 18+
- npm or yarn
- `c8` or `jest` for coverage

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

### Jest

```bash
npm install --save-dev jest
```

```bash
jest --coverage
```

## Exit Codes

- 0: Coverage passed (>= threshold)
- 1: Coverage failed (< threshold)
- 4: SKIP (no coverage tool found)

## See Also

- [GATES.md](GATES.md) - Full gate documentation
- [CHANGELOG.md](CHANGELOG.md) - Version history
