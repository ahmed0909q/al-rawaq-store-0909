FROM node:20-alpine AS base

RUN npm install -g pnpm

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml* ./

COPY lib/db/package.json ./lib/db/
COPY lib/api-zod/package.json ./lib/api-zod/
COPY artifacts/api-server/package.json ./artifacts/api-server/

RUN pnpm install --frozen-lockfile

COPY . .

RUN pnpm --filter @workspace/api-server build

ENV NODE_ENV=production
ENV PORT=8080
EXPOSE 8080

CMD [ "pnpm", "--filter", "@workspace/api-server", "start" ]