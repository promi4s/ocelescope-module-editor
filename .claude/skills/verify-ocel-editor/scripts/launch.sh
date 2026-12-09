#!/usr/bin/env bash
set -euo pipefail

REPO="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
VERIFY_ROOT="${VERIFY_ROOT:-/tmp/ocel-editor-verify}"
RUN_ID="${RUN_ID:-$(date +%Y%m%d-%H%M%S)-$$}"
RUN_DIR="$VERIFY_ROOT/$RUN_ID"
STATE="$RUN_DIR/state"
EVIDENCE="$RUN_DIR/evidence"
APP_COPY="$REPO/.verify-app-$RUN_ID"
SRC_DIRS=(app backend-modules frontend-modules)

free_port() {
  local p=$1
  while ss -ltnH "( sport = :$p )" | grep -q . || [ -n "$(docker ps -q --filter "publish=$p" 2>/dev/null)" ]; do
    p=$((p + 1))
  done
  echo "$p"
}

BACKEND_PORT="${BACKEND_PORT:-$(free_port 8201)}"
FRONTEND_PORT="${FRONTEND_PORT:-$(free_port 3201)}"

if [ ! -f "$REPO/frontend-modules/ocel-editor/src/api/ocelEditor.ts" ]; then
  echo "launch: the editor's API client is missing; run 'pnpm run build:modules' first" >&2
  exit 1
fi

mkdir -p "$STATE"/{tmp,plugins,logs} "$EVIDENCE"
cp -r "$REPO/data" "$STATE/data"

cat >"$RUN_DIR/env" <<ENV
RUN_ID=$RUN_ID
RUN_DIR=$RUN_DIR
STATE=$STATE
EVIDENCE=$EVIDENCE
APP_COPY=$APP_COPY
REPO=$REPO
BACKEND_PORT=$BACKEND_PORT
FRONTEND_PORT=$FRONTEND_PORT
BACKEND_URL=http://127.0.0.1:$BACKEND_PORT
FRONTEND_URL=http://127.0.0.1:$FRONTEND_PORT
GIT_REV=$(git -C "$REPO" rev-parse --short HEAD)$(git -C "$REPO" diff --quiet HEAD -- "${SRC_DIRS[@]}" || echo -dirty)
ENV

EXCLUDE="$(git -C "$REPO" rev-parse --path-format=absolute --git-path info/exclude)"
mkdir -p "$(dirname "$EXCLUDE")" "$APP_COPY"
grep -qxF '.verify-app-*' "$EXCLUDE" 2>/dev/null || echo '.verify-app-*' >>"$EXCLUDE"
for f in pages next.config.ts ocelescope.config.ts tsconfig.json package.json; do
  cp -r "$REPO/app/$f" "$APP_COPY/"
done
ln -s "$REPO/app/node_modules" "$APP_COPY/node_modules"

(
  cd "$REPO"
  TMPDIR="$STATE/tmp" \
    DATA_DIR="$STATE/data" \
    PLUGIN_DIR="$STATE/plugins" \
    FRONTEND_URL="http://127.0.0.1:$FRONTEND_PORT" \
    EXPOSE_ERROR_DETAILS=true \
    setsid uv run --frozen ocelescope-backend serve --host 127.0.0.1 --port "$BACKEND_PORT" \
    >"$STATE/logs/backend.log" 2>&1 &
  echo $! >"$STATE/backend.pid"
)

(
  cd "$APP_COPY"
  EXTERNAL_API_BASE_URL="http://127.0.0.1:$BACKEND_PORT" \
    NEXT_TELEMETRY_DISABLED=1 \
    setsid ./node_modules/.bin/next dev --hostname 127.0.0.1 --port "$FRONTEND_PORT" \
    >"$STATE/logs/frontend.log" 2>&1 &
  echo $! >"$STATE/frontend.pid"
)

wait_for() {
  local name=$1 url=$2 tries=${3:-180}
  for _ in $(seq "$tries"); do
    if curl -sf -o /dev/null --max-time 120 "$url"; then return 0; fi
    sleep 1
  done
  echo "launch: $name never answered $url; see $STATE/logs/$name.log" >&2
  return 1
}

wait_for backend "http://127.0.0.1:$BACKEND_PORT/modules/ocel/v1/default"
wait_for frontend "http://127.0.0.1:$FRONTEND_PORT/ocelEditor/editor"

echo "READY $RUN_DIR"
cat "$RUN_DIR/env"
