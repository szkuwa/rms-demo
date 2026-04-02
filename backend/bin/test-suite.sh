#!/usr/bin/env bash
set -Eeuo pipefail

DEBUG=${DEBUG:-0}
PROJECT_NAME="rms-test"
COMPOSE="docker compose -p ${PROJECT_NAME}"
APP_SERVICE="laravel.test"
DB_SERVICE="mysql"

# override default ports so we will be able to run this when dev stack is already running
export APP_PORT=18080
export VITE_PORT=15173
export FORWARD_DB_PORT=13306
export FORWARD_REDIS_PORT=16379
export FORWARD_MAILPIT_PORT=11025
export FORWARD_MAILPIT_DASHBOARD_PORT=18025
export FORWARD_MEILISEARCH_PORT=17700


cleanup() {
  if [ "$DEBUG" = "1" ]; then
    echo ""
    echo "==> DEBUG mode: containers are still running."
    echo "You can now inspect DB, logs, etc."
    echo "Press ENTER to clean up and exit..."
    read
  fi

  echo ""
  echo "==> Cleaning up Docker stack..."
  ${COMPOSE} down -v --remove-orphans
}

trap cleanup EXIT

echo "==> Starting Docker stack..."
${COMPOSE} up -d

echo "==> Waiting for MySQL healthcheck..."
for i in {1..60}; do
  STATUS="$(${COMPOSE} ps --format json ${DB_SERVICE} 2>/dev/null | grep -o '"Health":"[^"]*"' | head -n1 | cut -d'"' -f4 || true)"

  if [ "${STATUS}" = "healthy" ]; then
    echo "==> MySQL is healthy."
    break
  fi

  if [ "$i" -eq 60 ]; then
    echo "MySQL did not become healthy in time."
    exit 1
  fi

  sleep 2
done

echo "==> Using testing environment file..."
${COMPOSE} exec -T ${APP_SERVICE} cp .env.testing .env

echo "==> Ensuring application key exists in .env.testing..."
${COMPOSE} exec -T ${APP_SERVICE} php artisan key:generate --env=testing --force >/dev/null 2>&1 || true

echo "==> Running fresh migrations + seeders on testing DB..."
${COMPOSE} exec -T ${APP_SERVICE} php artisan migrate:fresh --seed --env=testing

echo "==> Running feature tests..."
${COMPOSE} exec -T ${APP_SERVICE} php artisan test --testsuite=Feature --env=testing

echo "==> Running integration tests..."
${COMPOSE} exec -T ${APP_SERVICE} php artisan test --testsuite=Integration --env=testing

