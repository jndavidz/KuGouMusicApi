# kugou_api 项目指令

> **分级**：L0 指令（仓级权威 · agent 每轮必读）｜**真源**：本文件（仓根）
> **全局规则**：`dev: agent/pi/AGENTS.md`（7 个 agent 共用）｜**文档纪律**：`dev: docs/doc-discipline.md`（全局主本）
> **状态**：现行｜**更新**：2026-12-13
> 路径约定：`ws:` = 本仓根；`dev:` = 全局 AGENTS.md「环境基线」定义的工作区根。本文件只留判据与指针，事实细节回 README / docs。

## 1. 定位

酷狗音乐 NodeJS 版 API 服务（HTTP 接口 + Docker 部署）。

## 2. 仓库属性（VERIFIED 2026-12-13）

- **fork**：`upstream` = `MakcRe/KuGouMusicApi`，`origin` = `jndavidz/KuGouMusicApi`。
- 本地工作分支 **`zxs`**（上游主干为 `main`）。
- **上游文档不改**：`docs/README.md` · `docs/ERRORCODES.md` · `docs/_coverpage.md` 均为上游文件。
- 自研文档：`docs/nas-build-guide.md` · `docs/agents/*`。

## 3. 命令

- 运行：`npm start`（`node app.js`）／开发：`npm run dev`（nodemon）
- 打包：`npm run pkgwin` / `pkglinux` / `pkglinux-arm64` / `pkgmacos` / `pkgmacos-arm64`
- 部署：`bash deploy.sh` / `docker-compose.yml`

## 4. 目录地图

| 路径 | 职责 |
|---|---|
| `app.js` · `index.js` | 服务入口 |
| `interface.d.ts` | 接口类型声明 |
| `docs/` | 上游文档 + 自研文档（见 §6） |
| `Dockerfile` · `docker-compose.yml` · `deploy.sh` | 部署 |

## 5. 硬红线

- **上游文档不改**；**永不 push upstream**。
- 同步只走 merge（`git fetch upstream && git merge upstream/main`），不 rebase。
- 账号 / 凭证 / Cookie 不入库、不入聊天。
- commit 按文件精确 `git add`。

## 6. 文档体系

| 文档 | 分级 | 一句话 |
|---|---|---|
| `README.md` | L1 权威（上游） | 项目介绍与接口总览 |
| `docs/README.md` · `docs/_coverpage.md` | L1 权威（上游） | 文档站首页与封面 |
| `docs/ERRORCODES.md` | L1 权威（上游） | 酷狗错误码表 |
| `docs/nas-build-guide.md` | L1 权威（自研） | NAS 部署指南 |
| `docs/agents/issue-tracker.md` · `docs/agents/domain.md` | L0 元文档 | 任务层与领域文档规则 |

**铁律**：新增 / 改名 / 迁移文档 → 同批更新本表；上游文件只读不改。

## 7. Agent skills

- Issue tracker：`.scratch/<feature>/`，规则见 `docs/agents/issue-tracker.md`
- Domain docs：`GLOSSARY.md`（需要时新建 `docs/adr/`），规则见 `docs/agents/domain.md`
