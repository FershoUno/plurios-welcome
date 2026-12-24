#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
DEB="${1:-}"
if [ -z "$DEB" ]; then
  DEB=$(find "$REPO_DIR" -maxdepth 1 -type f -name 'plurios-welcome_*_all.deb' | sort | tail -n 1)
fi

if [ ! -f "$DEB" ]; then
  printf 'Error: no se encontró el paquete: %s\n' "$DEB" >&2
  exit 1
fi

command -v dpkg-deb >/dev/null 2>&1 || { printf 'Error: dpkg-deb no está disponible\n' >&2; exit 1; }

printf '== info ==\n'
dpkg-deb --info "$DEB"
printf '\n== contents ==\n'
dpkg-deb --contents "$DEB"
printf '\n== checks ==\n'
dpkg-deb --contents "$DEB" | grep -q './usr/share/plurios/html/index.html'
dpkg-deb --contents "$DEB" | grep -q './usr/share/plurios/html/assets/plurios-logo.png'
printf 'OK\n'
