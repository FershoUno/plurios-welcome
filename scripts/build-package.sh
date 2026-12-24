#!/usr/bin/env bash
set -euo pipefail

# Empaqueta plurios-welcome como .deb.
# Diseñado para ejecutarse dentro del contenedor de build.
# Uso: build-package.sh [--source DIR] [--output DIR]

NAME="plurios-welcome"
VERSION="0.0.4"
ARCH="all"
MAINTAINER="Fersho Uno <fersh0un0@gmail.com>"
SECTION="web"

SOURCE_DIR=""
OUTPUT_DIR=""

usage() {
  printf 'Uso: %s [--source DIR] [--output DIR]\n' "${0##*/}" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --source)
      [ "$#" -ge 2 ] || { printf 'Error: --source requiere un valor\n' >&2; exit 2; }
      SOURCE_DIR="$2"
      shift 2
      ;;
    --output)
      [ "$#" -ge 2 ] || { printf 'Error: --output requiere un valor\n' >&2; exit 2; }
      OUTPUT_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Error: opción no reconocida: %s\n' "$1" >&2
      usage
      exit 2
      ;;
  esac
done

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)

if [ -z "$SOURCE_DIR" ]; then
  SOURCE_DIR="$REPO_DIR"
fi
if [ -z "$OUTPUT_DIR" ]; then
  OUTPUT_DIR="$REPO_DIR/dist"
fi

for cmd in dpkg-deb fakeroot find du awk sed; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf 'Error: falta la herramienta requerida: %s\n' "$cmd" >&2
    exit 1
  fi
done

if [ ! -d "$SOURCE_DIR/DEBIAN" ] || [ ! -f "$SOURCE_DIR/DEBIAN/control" ]; then
  printf 'Error: no se encontró DEBIAN/control en %s\n' "$SOURCE_DIR" >&2
  exit 1
fi
if [ ! -d "$SOURCE_DIR/usr/share/plurios/html" ]; then
  printf 'Error: no se encontró usr/share/plurios/html en %s\n' "$SOURCE_DIR" >&2
  exit 1
fi
if [ ! -f "$SOURCE_DIR/usr/share/plurios/html/index.html" ]; then
  printf 'Error: falta index.html en el origen\n' "$SOURCE_DIR" >&2
  exit 1
fi

umask 022

TMPDIR_BUILD=$(mktemp -d)
cleanup() {
  rm -rf -- "$TMPDIR_BUILD"
}
trap cleanup EXIT INT TERM HUP

WORKDIR="$TMPDIR_BUILD/${NAME}_${VERSION}_${ARCH}"
mkdir -p -- "$WORKDIR/DEBIAN" "$WORKDIR/usr/share/plurios/html"

cp -a -- "$SOURCE_DIR/DEBIAN/." "$WORKDIR/DEBIAN/"
cp -a -- "$SOURCE_DIR/usr/share/plurios/html/." "$WORKDIR/usr/share/plurios/html/"

SIZE=$(du -ks --exclude=DEBIAN "$WORKDIR" | awk '{print $1}')

sed -i "s/CHANGE_NAME/$NAME/g" "$WORKDIR/DEBIAN/control"
sed -i "s/CHANGE_VERSION/$VERSION/g" "$WORKDIR/DEBIAN/control"
sed -i "s/CHANGE_ARCH/$ARCH/g" "$WORKDIR/DEBIAN/control"
sed -i "s/CHANGE_MAINTAINER/$MAINTAINER/g" "$WORKDIR/DEBIAN/control"
sed -i "s/CHANGE_SECTION/$SECTION/g" "$WORKDIR/DEBIAN/control"
sed -i "s/CHANGE_SIZE/$SIZE/g" "$WORKDIR/DEBIAN/control"

# Normalizar permisos
find "$WORKDIR" -type d -exec chmod 755 {} +
find "$WORKDIR" -type f -exec chmod 644 {} +

mkdir -p -- "$OUTPUT_DIR"
OUT_DEB="$OUTPUT_DIR/${NAME}_${VERSION}_${ARCH}.deb"
TMP_DEB="$OUT_DEB.tmp"

rm -f -- "$TMP_DEB"
fakeroot dpkg-deb --build --root-owner-group "$WORKDIR" "$TMP_DEB" >/dev/null

if [ ! -s "$TMP_DEB" ]; then
  printf 'Error: el paquete generado está vacío o no existe\n' >&2
  exit 1
fi

dpkg-deb --info "$TMP_DEB" >/dev/null
dpkg-deb --contents "$TMP_DEB" >/dev/null

mv -f -- "$TMP_DEB" "$OUT_DEB"

printf 'Paquete generado: %s\n' "$OUT_DEB"
