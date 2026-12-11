#!/bin/bash
# Tailscale 高级管理兼容入口
# 兼容入口：实际逻辑统一由 scripts/linux_tools.sh 维护；保留旧下载路径不失效。
set -e

MODE="--tailscale"
URL="${LINUX_TOOLS_URL:-https://raw.githubusercontent.com/linuxhobby/ProxmoxVE/main/scripts/linux_tools.sh}"
TMP="$(mktemp /tmp/linux_tools.XXXXXX.sh)"
trap 'rm -f "$TMP"' EXIT

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    MODE="--help"
fi

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$URL" -o "$TMP"
elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$TMP" "$URL"
else
    echo "需要 curl 或 wget 才能下载整合工具箱" >&2
    exit 1
fi

bash "$TMP" "$MODE"
