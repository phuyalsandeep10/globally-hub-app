#!/bin/sh
set -eu

APP_ENV_VAL="${APP_ENV:-${REACT_APP_ENV:-production}}"
APP_VERSION_VAL="${APP_VERSION:-${REACT_APP_VERSION:-latest}}"
API_BASE_URL_VAL="${API_BASE_URL:-${REACT_APP_API_BASE_URL:-/api/v1}}"

cat <<EOF > /usr/share/nginx/html/config.js
window.__APP_CONFIG__ = {
  env: "${APP_ENV_VAL}",
  version: "${APP_VERSION_VAL}",
  apiBaseUrl: "${API_BASE_URL_VAL}"
};
EOF

exec nginx -g "daemon off;"
