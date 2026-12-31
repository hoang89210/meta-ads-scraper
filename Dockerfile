# Playwright image matching playwright@1.61.0 (browsers preinstalled)
FROM mcr.microsoft.com/playwright:v1.61.0-noble

WORKDIR /app

ENV NEXT_TELEMETRY_DISABLED=1 \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

# Build tools in case better-sqlite3 has no prebuilt binary for this platform
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json ./
RUN npm ci --include=dev

COPY . .
RUN npm run build && npm prune --omit=dev

ENV NODE_ENV=production \
    DATA_DIR=/data \
    NODE_OPTIONS=--max-old-space-size=384

EXPOSE 3000
CMD ["sh", "-c", "exec npx next start -H 0.0.0.0 -p ${PORT:-3000}"]
