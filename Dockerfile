# 镜像源基线：dev: docs/nas/nas-image-build-deploy.md「构建源与镜像源基线」
ARG ALPINE_MIRROR=mirrors.aliyun.com
ARG NPM_REGISTRY=https://registry.npmmirror.com

FROM node:lts-alpine AS deps
ARG ALPINE_MIRROR
ARG NPM_REGISTRY

# npm/pnpm 走国内镜像（npmmirror）；锁定 pnpm 版本（与 PC 侧一致）
RUN --mount=type=cache,target=/root/.npm \
    npm config set registry "${NPM_REGISTRY}" \
    && npm install -g pnpm@12.23.0 --registry="${NPM_REGISTRY}"

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# 设置 pnpm 使用国内镜像源并安装依赖
RUN --mount=type=cache,target=/root/.npm \
    --mount=type=cache,target=/root/.local/share/pnpm \
    pnpm config set registry "${NPM_REGISTRY}" \
    && pnpm install --prod --frozen-lockfile


FROM node:lts-alpine
ARG ALPINE_MIRROR

# apk 换国内镜像（阿里云）加速 tini 安装
RUN sed -i "s|dl-cdn.alpinelinux.org|${ALPINE_MIRROR}|g" /etc/apk/repositories \
    && apk add --no-cache tini

ENV NODE_ENV=production

WORKDIR /app

COPY --chown=node:node --from=deps /app/node_modules ./node_modules
COPY --chown=node:node . ./

USER node

EXPOSE 3001

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "app.js"]