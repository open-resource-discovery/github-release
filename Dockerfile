# Stage 1: Build
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build

WORKDIR /app

COPY package.json package-lock.json .npmrc ./
RUN npm install --global --ignore-scripts npm@12.2.3 && npm ci

COPY . .
RUN npm run build
RUN test -f /app/dist/src/main.js

RUN npm prune --production
RUN rm -rf ./src \
           ./package-lock.json \
           ./.npmrc \
           ./tsconfig.json \
           ./tsconfig.prod.json

# Stage 2: Production
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33

WORKDIR /app

COPY --from=build /app /app
RUN apk add --no-cache git

ENTRYPOINT ["node", "/app/dist/src/main.js"]
