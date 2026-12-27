# laboratorio 3 - italo molina

# etapa 1: compilacion
FROM node:24-alpine AS compilacion
WORKDIR /app
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY nest-cli.json tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN pnpm run build

# etapa 2: solo dependencias de produccion
FROM node:24-alpine AS produccion
WORKDIR /app
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --prod --frozen-lockfile

# etapa 3: imagen final
FROM node:24-alpine
WORKDIR /app
COPY --from=compilacion /app/package.json ./
COPY --from=compilacion /app/dist ./dist
COPY --from=produccion /app/node_modules ./node_modules
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]
