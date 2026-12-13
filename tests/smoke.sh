#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:?Usage: $0 <image-ref>}"
CTR="hc-smoke-$$"
TMPDIR="$(mktemp -d)"

cleanup() {
  docker rm -f "$CTR" >/dev/null 2>&1 || true
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

chmod 777 "$TMPDIR"

echo "==> Starting Healthchecks container (non-root UID 1000, SQLite in /data)"
docker run -d --name "$CTR" \
  --cap-drop ALL --security-opt no-new-privileges:true \
  -v "${TMPDIR}:/data" \
  -e DB=sqlite \
  -e DB_NAME=/data/hc.sqlite \
  -e SECRET_KEY="smoke-test-secret-key-not-for-prod" \
  -e ALLOWED_HOSTS="*" \
  -e SITE_ROOT="http://127.0.0.1:8000" \
  -e GUNICORN_WORKERS="2" \
  "$IMAGE" >/dev/null

echo "==> Waiting for Docker HEALTHCHECK status=healthy"
for _ in $(seq 1 45); do
  st="$(docker inspect -f '{{.State.Health.Status}}' "$CTR")"
  [ "$st" = "healthy" ] && break
  sleep 1
done
if [ "$(docker inspect -f '{{.State.Health.Status}}' "$CTR")" != "healthy" ]; then
  docker logs "$CTR" || true
  exit 1
fi

echo "==> Verifying non-root execution, /health endpoint, and Django web response"
[ "$(docker exec "$CTR" id -u)" = "1000" ]
docker exec "$CTR" /opt/healthchecks/.venv/bin/python /opt/healthchecks/fetchstatus.py | grep "Status OK" >/dev/null
docker exec "$CTR" python3 -c "import urllib.request; r = urllib.request.urlopen('http://127.0.0.1:8000/'); assert r.status == 200 and b'Healthchecks' in r.read()"

echo "==> Negative healthcheck test (stopped Gunicorn)"
if docker run --rm --entrypoint /opt/healthchecks/.venv/bin/python "$IMAGE" /opt/healthchecks/fetchstatus.py 2>/dev/null; then
  echo "ERROR: healthcheck passed with Gunicorn stopped!" >&2
  exit 1
fi
echo "==> Healthchecks smoke test PASSED."
