# Gyrus runtime: next-socketio
FROM node:22-bookworm-slim AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
ARG NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY
RUN NEXT_PUBLIC_WEBSOCKET_URL=/ npm run build && mkdir -p public
FROM node:22-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production
COPY package*.json ./
RUN npm ci --omit=dev
COPY --from=builder --chown=node:node /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.* ./
COPY --from=builder /app/src ./src
COPY --from=builder /app/websocket ./websocket
USER node
EXPOSE 3000 3002
CMD ["node", "node_modules/next/dist/bin/next", "start"]
