#!/usr/bin/env bash
set -euo pipefail

# 无论从哪个目录调用脚本，都先定位到仓库根目录。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BOOK_DIR="${PROJECT_ROOT}/output/bookdown"
BOOK_OUTPUT="${BOOK_DIR}/_book"
PUBLIC_DIR="${PROJECT_ROOT}/docs"
BUILD_OUTPUT="$(mktemp -d "${TMPDIR:-/tmp}/boosting-bookdown.XXXXXX")"
trap 'rm -rf -- "${BUILD_OUTPUT}"' EXIT

echo "[1/3] 使用 bookdown::bs4_book 渲染 HTML 讲义……"
(
  cd "${BOOK_DIR}"
  Rscript -e 'bookdown::render_book("index.Rmd", "bookdown::bs4_book", output_dir = commandArgs(TRUE)[1])' "${BUILD_OUTPUT}"
)

if [[ ! -f "${BUILD_OUTPUT}/index.html" ]]; then
  echo "错误：渲染结束后未找到 ${BUILD_OUTPUT}/index.html" >&2
  exit 1
fi

echo "[2/3] 同步本地预览目录与待发布的 docs/……"
mkdir -p "${BOOK_OUTPUT}" "${PUBLIC_DIR}"
rsync -a --delete "${BUILD_OUTPUT}/" "${BOOK_OUTPUT}/"
rsync -a --delete "${BUILD_OUTPUT}/" "${PUBLIC_DIR}/"

# 多数静态托管服务识别此文件后，会直接发布生成的 HTML，
# 不再尝试使用 Jekyll 二次处理以下划线开头的路径。
touch "${PUBLIC_DIR}/.nojekyll"

echo "[3/3] 完成：${PUBLIC_DIR}/index.html"
