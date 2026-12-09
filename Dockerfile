# syntax=docker/dockerfile:1
# Amane 元数据管理服务

# --- 前端构建阶段 ---
# 前端产物与架构无关: 固定在建构机架构上跑, 否则 arm64 那一路要在 QEMU 下跑 node,
# 会以 Illegal instruction 崩溃或静默挂死.
FROM --platform=$BUILDPLATFORM node:26-slim AS web-builder
WORKDIR /app/web
RUN npm install -g pnpm@11
# pnpm-workspace.yaml 含 allowBuilds; 必须在 install 前拷入, 否则 ERR_PNPM_IGNORED_BUILDS
COPY web/package.json web/pnpm-lock.yaml web/pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY web/ .
RUN pnpm build

# --- Python 依赖阶段 ---
FROM python:3.14-slim AS base
WORKDIR /app
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv
# 镜像仅使用基础镜像的解释器, 禁止下载; Python 版本必须满足 .python-version.
ENV UV_PYTHON_PREFERENCE=only-system UV_PYTHON_DOWNLOADS=never

COPY pyproject.toml uv.lock README.md .python-version ./
COPY src ./src
RUN uv sync --no-dev --frozen --no-editable

# --- 最终镜像 ---
FROM base
# libgomp1: 超分二进制的运行时依赖, Real-ESRGAN 与 waifu2x 都动态链接 libgomp.
# postgresql-client: r18.dev dump 导入走 psql -f 子进程 (见 docs/dev/crawlers.md). 不配 r18 时无害.
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 postgresql-client \
    && rm -rf /var/lib/apt/lists/*
COPY alembic.ini ./
COPY --from=web-builder /app/web/dist ./web/dist

EXPOSE 8000
VOLUME ["/data", "/media"]

ENV AMANE_DATA_DIR=/data
ENV AMANE_LOG_DIR=/data/logs
ENV PATH="/app/.venv/bin:$PATH"
ENV UV_NO_SYNC=1

CMD ["python", "-m", "amane.server"]
