FROM node:22-slim AS build
WORKDIR /app
COPY backend/package*.json backend/
COPY frontend/package*.json frontend/
RUN npm ci --prefix backend --ignore-scripts && npm ci --prefix frontend
COPY . .
# এই প্রজেক্ট prisma migrate ব্যবহার করে না, তাই schema-engine ডাউনলোডের দরকার নেই
ENV PRISMA_SCHEMA_ENGINE_BINARY=/bin/true
RUN npm run build --prefix backend && npm run build --prefix frontend && npm prune --omit=dev --ignore-scripts --prefix backend

FROM node:22-slim
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /app/backend backend
COPY --from=build /app/frontend/dist frontend/dist
USER node
WORKDIR /app/backend
CMD ["node", "dist/main.js"]
