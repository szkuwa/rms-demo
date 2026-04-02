#!/usr/bin/env bash
set -Eeuo pipefail

DEBUG=${DEBUG:-0}
QUIET=${QUIET:-1} # 1 = docker/migrate/seed+tests do loga, 0 = wszystko na stdout
START_TS=$(date +%s)

PROJECT_NAME="rms-test"
COMPOSE="docker compose -p ${PROJECT_NAME}"
APP_SERVICE="laravel.test"
DB_SERVICE="mysql"

# kolory
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
LOG_DIR="storage/logs"
LOG_FILE="${LOG_DIR}/test-suite-${TIMESTAMP}.log"

# override default ports so we will be able to run this when dev stack is already running
export APP_PORT=18080
export VITE_PORT=15173
export FORWARD_DB_PORT=13306
export FORWARD_REDIS_PORT=16379
export FORWARD_MAILPIT_PORT=11025
export FORWARD_MAILPIT_DASHBOARD_PORT=18025
export FORWARD_MEILISEARCH_PORT=17700


cleanup() {
  local end_ts elapsed
  end_ts=$(date +%s)
  elapsed=$(( end_ts - START_TS ))

  if [ "$DEBUG" = "1" ]; then
    echo ""
    echo -e "${YELLOW}==> DEBUG mode: containers are still running.${NC}"
    echo "You can now inspect DB, logs, etc."
    echo "Press ENTER to clean up and exit..."
    read
  fi

  echo ""
  echo -e "${BLUE}==> Cleaning up Docker stack...${NC}"

  if [ "$QUIET" = "1" ]; then
    ${COMPOSE} down -v --remove-orphans >> "$LOG_FILE" 2>&1 || true
    echo "===== cleanup at $(date), elapsed ${elapsed}s =====" >> "$LOG_FILE"
  else
    ${COMPOSE} down -v --remove-orphans || true
    echo "Elapsed: ${elapsed}s"
  fi
}


trap cleanup EXIT

if [ "$QUIET" = "1" ]; then
  mkdir -p "$LOG_DIR"
  echo "===== $(date) =====" >> "$LOG_FILE"
fi

exec_cmd() {
  # usage: exec_cmd "desc" console_flag cmd...
  local desc="$1"
  local console="$2"
  shift 2

  echo -e "${BLUE}==> ${desc}${NC}"

  if [ "$QUIET" = "1" ]; then
    if [ "$console" = "1" ]; then
      "$@" 2>&1 | tee -a "$LOG_FILE"
    else
      "$@" >> "$LOG_FILE" 2>&1
    fi
  else
    "$@"
  fi
}

exec_cmd "Starting Docker stack..." 0 \
  ${COMPOSE} up -d

echo -e "${BLUE}==> Waiting for MySQL healthcheck...${NC}"
for i in {1..60}; do
  STATUS="$(${COMPOSE} ps --format json ${DB_SERVICE} 2>/dev/null | grep -o '"Health":"[^"]*"' | head -n1 | cut -d'"' -f4 || true)"

  if [ "${STATUS}" = "healthy" ]; then
    echo -e "${GREEN}==> MySQL is healthy.${NC}"
    break
  fi

  if [ "$i" -eq 60 ]; then
    echo -e "${RED}MySQL did not become healthy in time.${NC}"
    exit 1
  fi

  sleep 2
done

exec_cmd "Using testing environment file..." 0 \
  ${COMPOSE} exec -T ${APP_SERVICE} cp .env.testing .env

exec_cmd "Clearing Laravel caches..." 0 \
  ${COMPOSE} exec -T ${APP_SERVICE} php artisan optimize:clear

exec_cmd "Running fresh migrations + seeders on testing DB..." 0 \
  ${COMPOSE} exec -T ${APP_SERVICE} php artisan migrate:fresh --seed --env=testing

echo -e "${YELLOW}==> Running feature tests...${NC}"
if ! exec_cmd "Feature tests" 1 \
  ${COMPOSE} exec -T ${APP_SERVICE} php artisan test --testsuite=Feature --env=testing; then
  echo -e "${RED}==> Feature tests FAILED${NC}"
  exit 1
fi
echo -e "${GREEN}==> Feature tests PASSED${NC}"

echo ""
echo -e "${YELLOW}==> Running integration tests...${NC}"
if ! exec_cmd "Integration tests" 1 \
  ${COMPOSE} exec -T ${APP_SERVICE} php artisan test --testsuite=Integration --env=testing; then
  echo -e "${RED}==> Integration tests FAILED${NC}"
  exit 1
fi
echo -e "${GREEN}==> Integration tests PASSED${NC}"

END_TS=$(date +%s)
ELAPSED=$(( END_TS - START_TS ))

echo ""
echo -e "${GREEN}==> ALL TESTS PASSED in ${ELAPSED}s${NC}"
if [ "$QUIET" = "1" ]; then
  echo -e "${BLUE}(full log: ${LOG_FILE})${NC}"
fi

