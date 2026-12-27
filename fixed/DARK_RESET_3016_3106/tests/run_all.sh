#!/usr/bin/env bash
# Ejecuta todas las pruebas disponibles fuera de macOS.
#   - check_pbxproj.py    el proyecto Xcode referencia todo lo que existe
#   - check_swift_static  sanity de los .swift (sin compilador de Swift)
#   - ui_test.mjs         interfaz real en Chromium con puente nativo simulado
#
# Requisitos para la prueba de interfaz: node 18+, playwright y un Chromium
# (por defecto usa /usr/local/bin/chromium; ajusta CHROMIUM_BIN si es otro).
set -u

cd "$(dirname "$0")/.." || exit 1
status=0

echo "== 1/3 proyecto Xcode =="
python3 tests/check_pbxproj.py || status=1

echo
echo "== 2/3 estática de Swift =="
python3 tests/check_swift_static.py || status=1

echo
echo "== 3/3 interfaz (Chromium) =="
if command -v node >/dev/null 2>&1 && [ -d "/usr/lib/node_modules/playwright" ]; then
  NODE_PATH="${NODE_PATH:-/usr/lib/node_modules}" node tests/ui_test.mjs || status=1
else
  echo "UI_TEST_SKIPPED (falta node o playwright)"
fi

echo
if [ "$status" -eq 0 ]; then
  echo "TODO_OK"
else
  echo "HAY_FALLOS"
fi
exit "$status"
