#!/usr/bin/env bash
# Tests for v1.16.0: verify-deploy, archive, audit-hooks

set -u

WFCTL="$(cd "$(dirname "$0")/.." && pwd)/skills/grill-then-implement/scripts/wfctl.sh"

echo "=== 测试 1: help 显示新命令 ==="
bash "$WFCTL" help | grep -E "verify-deploy|archive|audit-hooks" && echo "✅ 三个新命令都在 help 中" || echo "❌ 新命令不在 help 中"

echo ""
echo "=== 测试 2: archive 缺失任务目录 ==="
OUT=$(bash "$WFCTL" archive /nonexistent test-slug 2>&1)
echo "$OUT" | grep -q "目录不存在" && echo "✅ archive 正确报错" || echo "❌ archive 未报错"

echo ""
echo "=== 测试 3: verify-deploy 运行 ==="
OUT=$(bash "$WFCTL" verify-deploy . 2>&1)
echo "$OUT" | grep -q "验收窗口" && echo "✅ verify-deploy 运行" || echo "❌ verify-deploy 失败"

echo ""
echo "=== 测试 4: audit-hooks 运行 ==="
OUT=$(bash "$WFCTL" audit-hooks . 2>&1)
echo "$OUT" | grep -q "audit-hooks" && echo "✅ audit-hooks 运行" || echo "❌ audit-hooks 失败"

echo ""
echo "=== 测试完成 ==="
