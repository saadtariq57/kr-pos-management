# Build stage
FROM node:22-bookworm-slim AS builder
WORKDIR /app

# Install dependencies first (better layer caching)
COPY package*.json ./
RUN npm ci

# Copy source and build
COPY . .
RUN npm run build

# Runtime stage
FROM node:22-bookworm-slim AS runner
WORKDIR /app

ENV NODE_ENV=production

# Copy package files and install production deps only
COPY package*.json ./
RUN npm ci --omit=dev

# Copy built application from builder
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.mjs ./next.config.mjs
COPY --from=builder /app/src ./src

# Expose ports (Next.js default 3000, WebSocket server likely 3001)
EXPOSE 3000 3001

# Start both Next.js and WebSocket server via npm start (uses ecosystem.config.cjs with PM2)
CMD ["npm", "run", "start"]
