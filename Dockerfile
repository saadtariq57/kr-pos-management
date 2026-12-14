# Multi-stage build for Next.js + WebSocket server
FROM node:22-bookworm-slim AS base
WORKDIR /app
ENV NODE_ENV=production

# Install dependencies only when needed
FROM base AS deps
COPY package.json package-lock.json* ./
RUN npm ci --omit=dev

# Build the Next.js application
FROM base AS builder
COPY package.json package-lock.json* ./
RUN npm ci
COPY . .
RUN npm run build

# Production image
FROM base AS runner
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/websocket ./websocket
COPY --from=builder /app/package.json ./package.json

# Expose Next.js port and WebSocket server port
EXPOSE 3000 3001

# Start both Next.js and WebSocket server
CMD ["sh", "-c", "node websocket/server.js & npm run start"]
