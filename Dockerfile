# Stage 1: Build
FROM node:26.14.0-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS build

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
FROM node:26.14.0-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb

WORKDIR /app

COPY --from=build /app /app
RUN apk add --no-cache git

ENTRYPOINT ["node", "/app/dist/src/main.js"]
