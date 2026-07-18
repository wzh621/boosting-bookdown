#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if ! git -C "${PROJECT_ROOT}" rev-parse --git-dir >/dev/null 2>&1; then
  echo "错误：请先在项目根目录初始化 Git 仓库。" >&2
  exit 1
fi

# core.hooksPath 是仓库级配置，不会影响电脑上的其他 Git 项目。
git -C "${PROJECT_ROOT}" config core.hooksPath scripts/git-hooks
chmod +x "${PROJECT_ROOT}/scripts/git-hooks/pre-commit"
chmod +x "${PROJECT_ROOT}/scripts/git-hooks/post-commit"

echo "已启用提交钩子：自动重建并自动推送到 Gitee 与 GitHub"
