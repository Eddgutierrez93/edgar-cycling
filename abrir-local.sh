#!/usr/bin/env bash
set -e
PORT=8080
URL="http://localhost:${PORT}"
echo "Iniciando servidor HTTP en ${URL} ..."

if command -v open >/dev/null 2>&1; then
  (sleep 1 && open "${URL}") &
elif command -v xdg-open >/dev/null 2>&1; then
  (sleep 1 && xdg-open "${URL}") &
fi

if command -v python3 >/dev/null 2>&1; then
  python3 -m http.server "${PORT}"
elif command -v python >/dev/null 2>&1; then
  python -m http.server "${PORT}"
else
  echo "No se encontró Python 3. Instálalo o usa npx serve ."
  exit 1
fi
