# syntax=docker/dockerfile:1.7
# Hanzo Build — native Go spa build, served by hanzoai/spa.
FROM ghcr.io/hanzoai/spa:sha-957ce25@sha256:ab55798661b204872b84f679ffe6ef85d2840b4bf04151fa121b87f33de0aec9 AS spa

FROM node:24-alpine AS build
WORKDIR /build
ENV CI=true PNPM_HOME=/pnpm PATH=$PNPM_HOME:$PATH
COPY --from=spa /spa /usr/local/bin/spa
RUN corepack enable && corepack prepare pnpm@11.24.0 --activate

# Manifests first so a source edit re-runs the build and not the resolve.
#
# pnpm-workspace.yaml is REQUIRED even though this repo has no workspace
# members: every dependency is `catalog:`, and the catalog lives in that file.
# It also carries the overrides that keep ONE copy of the gui runtime — two are
# two theme contexts, and every themed component then throws.
#
# FROZEN, and the lockfile ships. A resolver left free to drift builds a tree
# nobody ran; frozen, the image gets the tree the gate passed against.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

COPY tsconfig.json index.html ./
COPY src src

# `pnpm build` is `tsc --noEmit && spa build`, so the typecheck is part of
# the image.
RUN pnpm build \
 && [ -s dist/index.html ] \
 && [ -s dist/404.html ] \
 && [ -d dist/assets ]

# hanzoai/spa, not hanzoai/static, and not a webserver of our own: this is a
# client-routed SPA, so it needs index.html served for every path.
# Defaults: PORT=3000, ROOT=/public.
FROM ghcr.io/hanzoai/spa:sha-957ce25@sha256:ab55798661b204872b84f679ffe6ef85d2840b4bf04151fa121b87f33de0aec9
COPY --from=build /build/dist /public
EXPOSE 3000
