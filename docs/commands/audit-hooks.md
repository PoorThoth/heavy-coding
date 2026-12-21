# audit-hooks

English · [简体中文](audit-hooks.zh-CN.md)

## Usage

```bash
wfctl audit-hooks <args>
```

## Description

audit-hooks command for Heavy Coding v1.16.0.

## Examples

```bash
wfctl audit-hooks /path/to/repo
```

## Exit Codes

- 0: Success
- 1: Failure (missing directory, invalid arguments, etc.)
- 2: Partial success (warnings but no failures)

## See Also

- [GATES.md](../GATES.md) - Full gate documentation
- [CHANGELOG.md](../CHANGELOG.md) - Version history
