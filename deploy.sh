#!/bin/bash
# deploy.sh — kugou_api NAS 部署（WSL 侧权威路径，2026-12-17 重写）。
#
# 纪律（全仓统一）：镜像构建必须在 WSL 侧、每次构建第一步强制 preflight、以仓库为唯一权威、
# 杜绝版本漂移与更新未应用。旧版是 Windows Git Bash 脚本 + NAS 本地 compose --build（已废弃，
# 备份为 deploy.sh.bak-winshell-20261217）。
#
# 凭证（kugou_api.env / cookie）经 compose volume 只读挂载，不进构建上下文，无需传输。
# 用法（WSL）：cd /mnt/d/_work/repos/kugou_api && bash deploy.sh
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO"

echo ">>> [0/6] preflight（强制：compose 漂移 + 凭证检查；镜像新鲜度在部署后复检）"
PREFLIGHT_SKIP_IMAGE=1 bash deploy/preflight.sh || { echo "preflight 未通过，禁止构建/部署"; exit 1; }

NAS="zxsadmin@10.10.10.2"
NAS_DIR="/volume2/docker/kugou_api"
DOCKER="/usr/local/bin/docker"
IMAGE="kugou-api:latest"

command -v docker >/dev/null 2>&1 || { echo "docker 不可用：请在 WSL 内运行本脚本"; exit 1; }
echo ">>> docker: $(command -v docker)"

echo ">>> [1/6] lockfile 一致性校验（防 --frozen-lockfile 构建失败）"
if command -v pnpm >/dev/null 2>&1; then
  pnpm install --frozen-lockfile --lockfile-only && echo "    OK: package.json 与 pnpm-lock.yaml 一致"
elif command -v corepack >/dev/null 2>&1; then
  corepack pnpm install --frozen-lockfile --lockfile-only && echo "    OK: lockfile 一致"
else
  echo "    !!! 未检测到 pnpm/corepack，跳过（Dockerfile 内 --frozen-lockfile 会兜底校验）"
fi

echo ">>> [2/6] WSL 侧 docker build $IMAGE（构建上下文 = 仓库根）"
docker build -t "$IMAGE" . 2>&1 | tail -6

echo ">>> [3/6] NAS 侧预留回滚 tag"
ssh -o BatchMode=yes "$NAS" "$DOCKER tag $IMAGE kugou-api:previous 2>/dev/null || true"

echo ">>> [4/6] 镜像传输 WSL→NAS（docker save | load；不走 wsl.exe，避免损坏二进制流）"
docker save "$IMAGE" | ssh -o BatchMode=yes "$NAS" "$DOCKER load" 2>&1 | tail -2

echo ">>> [5/6] 同步 compose（仓库为权威；凭证 volume 已指向 NAS 权威位置，不覆盖）并 up --no-build"
scp -O -q -o BatchMode=yes docker-compose.yml "$NAS:$NAS_DIR/docker-compose.yml"
ssh -o BatchMode=yes "$NAS" "cd $NAS_DIR && $DOCKER compose up -d --no-build"

echo ">>> [6/6] 探活（3001 + 凭证链路）"
for _ in $(seq 1 12); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://10.10.10.2:3001/ || true)
  [ "$code" = "200" ] && break
  sleep 3
done
echo "    http://10.10.10.2:3001/ -> HTTP $code"
if [ "$code" != "200" ]; then
  echo "探活失败 → 回滚上一镜像"
  ssh -o BatchMode=yes "$NAS" "cd $NAS_DIR && $DOCKER tag kugou-api:previous $IMAGE && $DOCKER compose up -d --no-build"
  exit 1
fi
CK=$(cat /mnt/d/_work/dev/data/api-secrets/nas/musicAPI/kugou_cookie_header.txt 2>/dev/null | tr -d '\r\n ')
if [ -n "$CK" ]; then
  T1=$(curl -s --max-time 10 "http://10.10.10.2:3001/login/token?cookie=${CK}" | grep -o '"t1":"[^"]*"' | head -1)
  [ -n "$T1" ] && echo "    /login/token -> OK（凭证链路生效）" || echo "    !!! /login/token 失败，检查凭证"
fi
echo ">>> [7/6] 复检 preflight（镜像新鲜度 vs 仓库 HEAD）"
bash deploy/preflight.sh
echo "部署完成。"
