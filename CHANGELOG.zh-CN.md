# 变更日志

[English](CHANGELOG.md) · **简体中文**

## 1.18.0 — 2026-12-22

### 新增文档

- **docs/orchestrator-discipline.md**（双语）：主控行为铁律层
  - 四条硬规则：谎报防线（证据 = 命令 + rc + 回读）、最佳大于快速（推荐引测试证据）、技能完整执行（五步不跳步）、完成前自问（三问）
  - 每条规则带可机验判据，不是软描述
  - 与门禁的关系：门禁验证*任务做对了*；这一层验证*我说做对了是不是真的*
  - 实测实例：谎报（声称三个产物已创建，实际不存在）被回读当场抓住；规则写入 AGENTS.md，`test_orchestrator_rules.py` 13/13

## 1.17.0 — 2026-12-22

### 新增文档

- **docs/multi-agent-dispatch.md**（双语）：多域派卡层
  - 服务注册表确定性路由（路径前缀匹配，fail-closed）
  - 标志物跨域检测 → 子卡（`--parent`）
  - Kanban 看板状态机依赖门控（`dependency_wait`）
  - 冲突处理：设计分区 + worktree 隔离 + 合并时解决
  - 真实跨域任务实测（2026-12-22）：skim 主卡 + trade 子卡，全链完成
  - 与既有门禁的关系：这一层决定*谁拿任务*；门禁验证*单次任务产出了什么*

## 1.16.0 — 2026-12-21

### 新增命令

- **wfctl verify-deploy**：发版闸门检查
  - 验收窗口：dev → prod 间隔 ≥ 1 小时
  - 签字文件：`docs/签字-*.md` 或 `docs/发版-*.md`
  - 版本号同步：`APP_VERSION` / `web/package.json` / 页头小标签

- **wfctl archive**：规格持久化
  - 将 `.agents/tasks/<slug>/` 复制到 `docs/tasks/<slug>/`
  - 解决 worktree 删除后规格丢失的问题

- **wfctl audit-hooks**：护栏审计
  - 扫描所有绕过护栏的调用路径
  - 检查点：`build_item` / `resolve_dims` / `dims` 字典 / `batch_publish`

### 改进

- **测试日志落盘**：wfctl verify 强制落盘测试日志到 `build/test_logs/`
  - Python/Node 测试：`verify_<timestamp>.log`
  - Go 测试：`go_test_<timestamp>.log`

- **.gitignore 警告**：task_scaffold.py 检查 `.agents/` 是否在 `.gitignore` 里
  - 如果在，警告规格文件不会进版本库

### 文档更新

- **docs/GATES.md**：新增四节
  - 证据完整性
  - 发版闸门
  - 规格持久化
  - 覆盖率盲区

- **skills/code-gate/SKILL.md**：新增两节
  - 全局变量陷阱
  - 自证风险清单

### 背景

结合 SkuForge P-26 审计实况（2026-12-10）：
- 提交信息声称"全量回归 775 passed"，但 `build/` 下没有测试日志
- dev 写完 → 14 秒后 ff 进 prod → 5 秒后 push → 77 秒后重启服务
- `.gitignore:44 = /.agents/` ⇒ 规格文件只在 dev worktree 工作区里有

## 1.0.0-beta.1 — 2026-11-25

### 首次公开发布

**首个公开版本。** 十四道门稳定，已在实验仓和真实产品上跑通。


## 1.0.0-beta.1 — 2026-11-25

首个公开测试版。这套工作流本身已在日常开发中使用数月，这一版是第一次按「别人的机器」来打包。

**门禁（14 道）**：预检、先查现成、建票与任务书体检、工作区隔离、停滞看门狗、产物完整性、收敛、逐条 CR 真跑测试、测试与既有红基线、改动行覆盖、换行归一、运行账本、使用巡检。发布前每一道都用注入失败实跑过，注入 → 实际 rc 的对照表在 [`docs/GATES.zh-CN.md`](docs/GATES.zh-CN.md)。

**工具**
- `wfctl`（Bash）：`task` · `lookup` · `deleg` · `converge` · `verify` · `diffcov` · `stats` · `testbaseline` · `preflight` · `envcheck`
- `converge_check.py` v2.0：六项机械判据，逐条 CR 真跑 `[test: 文件::用例]`，不读报告自述
- `diffcov.py` + `covrunner.py`：改动行覆盖（Go `-coverprofile` / Python `sys.settrace`，零依赖）；Node 报 SKIP，绝不当通过
- `dispatch_verify.py`：产物哈希对真值（`--expect-count`、`--key-field`）
- `ledger_stats.py`：票数、返工率、白跑率、单票成本
- `gate_watch.py`：健康时静默，流程被绕开时报警

**可移植**
- 路径全部走 `HC_HOME` / `HC_SCRIPTS` / `HC_LEDGER` / `HC_ENV_FILE`
- 仓库 LF 归一（`.gitattributes`）、MIT、`install.sh`
- 全仓双语：每份文档都有英文基础版 + `*.zh-CN.md`；`WF_TEMPLATE_LANG=en` 会让 `wfctl task` 生成英文 SPEC / brief / 收敛报告

**已知限制**
- 主测 Windows + Git-Bash（MSYS）；Linux/macOS 预期可用但未实机验证
- Node / TypeScript 的改动行覆盖尚未测量（报 SKIP）
- 多 agent 协调未实现
- beta 期间命令名、参数名与退出码仍可能变化
