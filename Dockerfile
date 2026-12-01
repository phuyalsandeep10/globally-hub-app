# syntax=docker/dockerfile:1

FROM node:20-alpine AS builder
WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --network-timeout 100000

COPY public ./public
COPY src ./src

ARG REACT_APP_NODE_ENV=production
ARG REACT_APP_ENV=production
ARG REACT_APP_VERSION=dev
ARG REACT_APP_API_BASE_URL=/api/v1

ENV REACT_APP_NODE_ENV=${REACT_APP_NODE_ENV} \
    REACT_APP_ENV=${REACT_APP_ENV} \
    REACT_APP_VERSION=${REACT_APP_VERSION} \
    REACT_APP_API_BASE_URL=${REACT_APP_API_BASE_URL} \
    GENERATE_SOURCEMAP=false

RUN yarn build

FROM nginx:1.27-alpine AS runner

COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY docker/nginx-entrypoint.sh /docker-entrypoint.sh
COPY --from=builder /app/build /usr/share/nginx/html

RUN chmod +x /docker-entrypoint.sh \
    && mkdir -p /var/log/nginx /var/cache/nginx \
    && chown -R nginx:nginx /var/log/nginx /var/cache/nginx /usr/share/nginx/html /etc/nginx/nginx.conf

USER nginx
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz >/dev/null || exit 1

ENTRYPOINT ["/docker-entrypoint.sh"]
