#!/usr/bin/env bash
set -euo pipefail

# Allow Docker secret files for SECRET_KEY and DB_PASSWORD
if [ -n "${SECRET_KEY_FILE:-}" ] && [ -r "${SECRET_KEY_FILE}" ]; then
  SECRET_KEY="$(tr -d '\r\n' < "${SECRET_KEY_FILE}")"
  export SECRET_KEY
fi
if [ -n "${DB_PASSWORD_FILE:-}" ] && [ -r "${DB_PASSWORD_FILE}" ]; then
  DB_PASSWORD="$(tr -d '\r\n' < "${DB_PASSWORD_FILE}")"
  export DB_PASSWORD
fi

PIDS=()
cleanup() {
  echo "Shutdown signal received; terminating Healthchecks processes..."
  for pid in "${PIDS[@]}"; do
    kill -TERM "$pid" 2>/dev/null || true
  done
  wait || true
  exit 0
}
trap cleanup TERM INT

if [ "${DB:-sqlite}" = "sqlite" ]; then
  DB_DIR="$(dirname "${DB_NAME:-/data/hc.sqlite}")"
  if [ ! -w "${DB_DIR}" ]; then
    echo "WARN: ${DB_DIR} is not writable by uid $(id -u):$(id -g) (host bind-mount likely owned by root; run 'chown -R 1000:1000 ./data' on host for persistent SQLite DB). Falling back to /tmp/healthchecks-data." >&2
    mkdir -p /tmp/healthchecks-data
    export DB_NAME="/tmp/healthchecks-data/hc.sqlite"
  fi
fi

./manage.py migrate --noinput

./manage.py sendalerts --skip-checks &
PIDS+=($!)

./manage.py sendreports --loop --skip-checks &
PIDS+=($!)

if [ -n "${SMTPD_PORT:-}" ]; then
  ./manage.py smtpd --port "${SMTPD_PORT}" &
  PIDS+=($!)
fi

gunicorn hc.wsgi:application &
PIDS+=($!)

wait -n "${PIDS[@]}"
rc=$?
for pid in "${PIDS[@]}"; do
  kill -TERM "$pid" 2>/dev/null || true
done
wait || true
exit "${rc}"
