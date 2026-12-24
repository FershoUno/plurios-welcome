#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)

# Limpia solo artefactos de este proyecto.
rm -f -- "$REPO_DIR"/plurios-welcome_*_all.deb
rm -f -- "$REPO_DIR"/plurios-welcome_*_all.deb.tmp.*
rm -rf -- "$REPO_DIR/dist" "$REPO_DIR"/plurios-welcome_*_all "$REPO_DIR"/*.tmp
printf 'Artefactos locales del proyecto limpiados.\n'
