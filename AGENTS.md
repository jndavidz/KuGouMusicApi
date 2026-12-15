# kugou_api 项目指令

> **分级**：L0 指令（仓级权威 · agent 每轮必读）｜**更新**：2026-12-15
> **全局规则**：`dev: agent/pi/AGENTS.md`｜**文档纪律主本**：`dev: docs/doc-discipline.md`
> 路径前缀：`ws:` = 本仓根｜`dev:` / `repos:` 见全局 AGENTS.md「环境基线」

## 1. 是什么

酷狗音乐 NodeJS 版 API 服务（HTTP 接口 + Docker 部署）。

## 2. 仓库属性 / 上游

- **fork**：`upstream` = `MakcRe/KuGouMusicApi`，`origin` = `jndavidz/KuGouMusicApi`；本地工作分支 **`zxs`**（上游主干 `main`）。
- **上游文档不改**：`README.md`、`CLAUDE.md`、`docs/README.md`、`docs/ERRORCODES.md`、`docs/_coverpage.md` 均为上游文件；**永不 push upstream**；同步只走 merge（`git fetch upstream && git merge upstream/main`），不 rebase。
- 自研文档：[NAS 部署指南](docs/nas-build-guide.md) · [issue-tracker](docs/agents/issue-tracker.md) · [domain](docs/agents/domain.md)。

## 3. 命令 / 门禁

- 运行：`npm start`（`node app.js`）／开发：`npm run dev`；打包：`npm run pkgwin` / `pkglinux` / `pkglinux-arm64` / `pkgmacos` / `pkgmacos-arm64`。
- 部署：`bash deploy.sh` / `docker-compose.yml`。
- 文档门禁：`bash scripts/run-doc-checks.sh`；三区门禁：`bash /mnt/d/_work/repos/dual-pc-infra/check/doc-consistency-check.wsl.sh`。

## 4. 硬红线（机制管不到的部分）

- 上游文档不改；永不 push upstream；同步 merge 不 rebase。
- 账号 / 凭证 / Cookie 不入库、不入聊天。
- commit 按文件精确 `git add`。

## 5. Agent skills

- Issue tracker：`.scratch/<feature>/`，规则见 `docs/agents/issue-tracker.md`。
- Domain docs：`GLOSSARY.md`（本仓尚无 ADR，需要时新建），规则见 `docs/agents/domain.md`。
