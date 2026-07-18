#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
KNOWN_HOSTS="${SCRIPT_DIR}/github_known_hosts"

# 固定使用 GitHub 官方公布并已核验的 ED25519 主机公钥，
# 避免首次连接时盲目接受未知服务器指纹。
export GIT_SSH_COMMAND="ssh -o UserKnownHostsFile=${KNOWN_HOSTS} -o StrictHostKeyChecking=yes"

git -C "${PROJECT_ROOT}" push -u github main

