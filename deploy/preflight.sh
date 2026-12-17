#!/bin/bash
# kugou_api NAS 部署前置：以代码库为唯一权威，校验 compose 漂移与凭证文件。
#
# 规则（2026-12-17 全仓统一）：仓库 docker-compose.yml 是形态唯一来源；
# NAS 出现仓库没有的配置行 = 漂移，先回写仓库再部署；凭证值只在
# /volume2/dev/data/api-secrets/nas/musicAPI/（Drive 同步，PC D:\_work\dev 镜像），
# 容器以 :ro 挂载，不进构建上下文。
# 用法：bash deploy/preflight.sh   （WSL 侧）
set -u
NAS=${NAS:-zxsadmin@10.10.10.2}
DIR=${DIR:-/volume2/docker/kugou_api}
SECRETS=${SECRETS:-/volume2/dev/data/api-secrets/nas/musicAPI}
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/.." && pwd)
rc=0

echo "=== preflight: repo docker-compose.yml vs NAS $DIR/docker-compose.yml ==="
tmp=$(mktemp)
if ssh -o BatchMode=yes "$NAS" "cat $DIR/docker-compose.yml" > "$tmp" 2>/dev/null; then
  d=$(mktemp)
  diff -u "$REPO/docker-compose.yml" "$tmp" > "$d" 2>/dev/null || true
  lost=$(grep -E '^\+[^+]' "$d" | sed 's/^+//' | grep -vE '^[[:space:]]*(#|$)' || true)
  if [ -n "$lost" ]; then
    echo "🔴 docker-compose.yml: NAS 有仓库没有的内容（漂移，先回写仓库）："
    echo "$lost" | sed 's/^/    /'
    rc=1
  else
    echo "OK  docker-compose.yml: 无 NAS 独有内容"
  fi
  rm -f "$d"
else
  echo "WARN: 读不到 NAS compose（首次部署或 SSH 不通，跳过漂移检查）"
fi
rm -f "$tmp"

echo "=== 必填凭证文件（值不入库）==="
for f in kugou_api.env kugou_cookie_header.txt; do
  if ssh -o BatchMode=yes "$NAS" "[ -s $SECRETS/$f ]" 2>/dev/null; then
    echo "OK   $f"
  else
    echo "🔴 缺凭证 $f（权威位置 $SECRETS）"
    rc=1
  fi
done

[ "$rc" -ne 0 ] && echo "❌ 禁止部署：先回写仓库 / 补凭证"
exit "$rc"
