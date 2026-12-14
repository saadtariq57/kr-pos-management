# Build stage
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
RUN npm run build

# Production stage
FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

# Create non-root user
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Copy built assets and dependencies
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/websocket ./websocket
COPY --from=builder /app/next.config.mjs ./next.config.mjs

# Expose ports (Next.js default 3000, WebSocket server 3001)
EXPOSE 3000 3001

# Switch to non-root user
USER nextjs

# Start both processes using a simple script
CMD ["sh", "-c", "node websocket/server.js & npm run start"]
