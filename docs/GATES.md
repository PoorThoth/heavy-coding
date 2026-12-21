# 闸门详解（GATES.md）

本文档详解 Heavy Coding 工作流的 14 个闸门（检查点），每个闸门都是机器可验证的退出码，而非主观判断。

---

## 目录

1. [证据完整性](#证据完整性)
2. [发版闸门](#发版闸门)
3. [规格持久化](#规格持久化)
4. [覆盖率盲区](#覆盖率盲区)

---

## 证据完整性

### 问题

审计发现提交信息声称"全量回归 775 passed / 5 红"，但 `build/` 下没有测试日志，`.pytest_cache` mtime 仍是 11-21。唯一书面记录是 dev 的 converge 报告（自述报告，不是原始输出）。

### 解决方案

**wfctl verify 现在强制落盘测试日志**（v1.16.0）：

- Python/Node 测试：`build/test_logs/verify_<timestamp>.log`
- Go 测试：`build/test_logs/go_test_<timestamp>.log`

**converge 报告应该要求附带原始测试输出**（或至少指向日志文件路径）：

```markdown
## 测试证据
- 日志文件: build/test_logs/verify_20261221_143022.log
- 测试命令: pytest -q
- 结果: 16 passed, rc=0
```

### 原则

- **自述报告 ≠ 可复核证据**：报告说"测试通过"不算证据，日志文件才算。
- **日志文件不进版本库**（`build/` 通常在 .gitignore 里），但 converge 报告应该记录日志路径和关键输出。

---

## 发版闸门

### 问题

dev 写完 → 14 秒后 ff 进 prod → 5 秒后 push → 77 秒后重启服务。形式上走 prod←dev，实质上等于直推生产（无验收窗口、无签字）。

### 解决方案

**新增 `wfctl verify-deploy` 命令**（v1.16.0），检查三件事：

1. **验收窗口**：dev 和 prod 是否有至少 1 小时间隔
   - 计算 dev 和 master 分支最后提交的时间差
   - 间隔 < 3600 秒 ⇒ 红灯

2. **签字文件**：`docs/签字-*.md` 或 `docs/发版-*.md`
   - 记录签的是哪个 commit、依据哪次测试、谁签、有效期

3. **版本号同步**：三处版本号一致
   - `APP_VERSION`（server/app.py）
   - `web/package.json`
   - 页头小标签（src/main.js）
   - 至少 2 处存在且一致 ⇒ 绿灯；不一致 ⇒ 红灯

### 用法

```bash
wfctl verify-deploy /path/to/repo
```

### 发版清单（五件齐才算发完）

1. ✅ 测试全绿（或既有红基线已记录）
2. ✅ 签字文件已创建（`docs/签字-<日期>-<描述>.md`）
3. ✅ 三处版本号同步
4. ✅ 验收窗口 ≥ 1 小时（dev → prod）
5. ✅ converge 报告已归档（`docs/tasks/<slug>/`）

---

## 规格持久化

### 问题

`.gitignore:44 = /.agents/` ⇒ 整个 `.agents/` 被忽略，SPEC.md 和 converge 报告只在 dev worktree 工作区里有，一旦 worktree 被删就没了。

### 解决方案

**新增 `wfctl archive` 命令**（v1.16.0）：

```bash
wfctl archive /path/to/repo <slug>
```

功能：
- 将 `.agents/tasks/<slug>/` 下的 SPEC.md、brief.md、converge-*.md 复制到 `docs/tasks/<slug>/`
- 复制后进版本库（`git add docs/tasks/<slug>/ && git commit`）

**task_scaffold.py 现在会警告 `.agents/` 是否在 .gitignore 里**（v1.16.0）：

```
⚠️  警告: .agents/ 在 .gitignore 里
    规格文件（SPEC.md, brief.md）不会进版本库，worktree 删除后会丢失
    建议: 运行 wfctl archive 将规格持久化到 docs/tasks/<slug>/
```

### 原则

- **规格不能只活在 worktree 里**：worktree 是临时工作区，规格应该进版本库。
- **归档时机**：任务完成后立即归档，不要等 worktree 删除后再找。

---

## 覆盖率盲区

### 问题

Go 的 `import` 行永远不产生覆盖计数，新增一行 import 就会被 diffcov 报成未执行。

### 解决方案

**diffcov.py 应该输出"为什么这些行未覆盖"的定性**（工具盲区 vs 本票引入）：

```bash
wfctl diffcov /path/to/repo --min 1.0
```

输出示例：

```
改动行覆盖: 32/32 行被执行（100.0%，阈值 100%）
工具盲区: 3 行（import 语句，永远不产生 line 事件）
```

### 覆盖率盲区清单

以下行永远不产生 line 事件（不是测试不够，而是工具盲区）：

| 语言 | 盲区 | 原因 |
|------|------|------|
| Go | `import` 语句 | Go 编译器不为 import 生成 counter |
| Python | `import` / `from ... import` | 模块级代码，不在函数内执行 |
| Python | docstring | 不是可执行语句 |
| Python | `else` / `except` | 如果条件永远不触发，计数器不增长 |
| JavaScript | `import` 语句 | ES6 模块加载，不是函数调用 |
| TypeScript | `import` 语句 | 同上 |

### 判定规则

- **工具盲区**：diffcov 应该标记为"SKIP"而非"未覆盖"
- **本票引入**：真正未覆盖的代码，需要补测试

### 原则

- **覆盖率不是目标**：100% 覆盖率不等于无 bug，只是说明测试跑过了所有代码路径。
- **盲区不是偷懒的借口**：工具盲区必须明确标记，不能模糊"未覆盖"和"不可能覆盖"的界限。

---

## 附录：闸门与退出码对照表

| 闸门 | 命令 | rc=0 | rc=1 | rc=2 | rc=3 | rc=4 |
|------|------|------|------|------|------|------|
| 测试日志落盘 | `wfctl verify` | 日志已落盘 | 测试失败 | — | — | — |
| 验收窗口 | `wfctl verify-deploy` | ≥1 小时 | <1 小时 | — | — | — |
| 签字文件 | `wfctl verify-deploy` | 文件存在 | 文件缺失 | — | — | — |
| 版本号同步 | `wfctl verify-deploy` | 一致 | 不一致 | — | — | — |
| 规格持久化 | `wfctl archive` | 归档成功 | 源文件缺失 | — | — | — |
| 改动行覆盖 | `wfctl diffcov` | ≥阈值 | <阈值 | — | — | 无法测量 |

---

**文档版本**：v1.16.0（2026-12-21）  
**最后更新**：2026-12-21