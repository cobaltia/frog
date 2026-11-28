FROM node:23 AS base

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable
RUN corepack prepare pnpm@10.1.0 --activate

WORKDIR /bot

COPY --chown=node:node pnpm-lock.yaml .
COPY --chown=node:node package.json .

FROM base AS builder

COPY --chown=node:node tsconfig.base.json .
COPY --chown=node:node src/ src/
COPY --chown=node:node prisma/ prisma/

RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile
RUN pnpm exec prisma generate
RUN pnpm run build

FROM builder AS runner

ENV NODE_ENV="production"
ENV NODE_OPTIONS="--enable-source-maps"

USER node

CMD ["pnpm", "run", "start"]
