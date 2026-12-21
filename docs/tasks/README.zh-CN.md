# 任务规格归档

[English](README.md) · **简体中文**

归档的任务规格。每个任务目录包含 SPEC.md、brief.md 和验收证据，通过 `wfctl archive` 从 `.agents/tasks/<slug>/` 持久化而来。

## 结构

```
docs/tasks/
  <slug>/
    SPEC.md
    brief.md
    verify-*.log
    converge-report.md
```
