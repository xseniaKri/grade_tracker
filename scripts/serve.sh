#!/usr/bin/env bash
set -euo pipefail
: "${DATABASE_URL:?Укажите DATABASE_URL}"
: "${BACKUP_DIR:?Укажите BACKUP_DIR для копирования по завершении сеанса}"
cd "$(dirname "$0")/.."
python_path="${PYTHON_BIN:-app/venv/bin/python}"
server_status=0
"$python_path" -m uvicorn app.main:app --host "${APP_HOST:-127.0.0.1}" --port "${APP_PORT:-8000}" &
server_pid=$!
trap 'kill -TERM "$server_pid" 2>/dev/null || true' INT TERM
wait "$server_pid" || server_status=$?
if kill -0 "$server_pid" 2>/dev/null; then
    wait "$server_pid" || server_status=$?
fi
trap - INT TERM
scripts/backup.sh
exit "$server_status"
