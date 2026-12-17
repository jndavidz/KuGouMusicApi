FROM node:lts-alpine AS deps

# npm/pnpm 走国内镜像（npmmirror）；锁定 pnpm 版本（与 PC 侧一致）
RUN npm config set registry https://registry.npmmirror.com \
    && npm install -g pnpm@12.23.0

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# 设置 pnpm 使用国内镜像源并安装依赖
RUN pnpm config set registry https://registry.npmmirror.com \
    && pnpm install --prod --frozen-lockfile


FROM node:lts-alpine

# apk 换国内镜像（阿里云）加速 tini 安装
RUN sed -i 's|dl-cdn.alpinelinux.org|mirrors.aliyun.com|g' /etc/apk/repositories \
    && apk add --no-cache tini

ENV NODE_ENV=production

WORKDIR /app

COPY --chown=node:node --from=deps /app/node_modules ./node_modules
COPY --chown=node:node . ./

USER node

EXPOSE 3001

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "app.js"]
