#!/usr/bin/env bash
# Copy PAL's launch/config packages to pal_config/ (git-ignored). They are PROPRIETARY:
# only fetch them if you may use them, and never commit or share them.
set -euo pipefail
usage() { echo "usage: pixi run fetch-pal-config ssh USER@HOST | docker IMAGE" >&2; exit 2; }
[ $# = 2 ] || usage
case "$2" in -*) usage ;; esac
SHARE=/opt/pal/ferrum/share
PKGS=(kangaroo_controller_configuration pal_local_joint_control)
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pal_config"
TMP="$(mktemp -d "$DEST.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
case "$1" in
  ssh) ssh "$2" "tar -C $SHARE -cf - ${PKGS[*]}" | tar -xf - -C "$TMP" ;;
  docker) docker run --rm --network none --entrypoint tar "$2" -C "$SHARE" -cf - "${PKGS[@]}" | tar -xf - -C "$TMP" ;;
  *) usage ;;
esac
for p in "${PKGS[@]}"; do
  [ -f "$TMP/$p/package.xml" ] || { echo "error: $p was not copied" >&2; exit 1; }
done
mkdir -p "$DEST"
for p in "${PKGS[@]}"; do rm -rf "${DEST:?}/$p"; mv "$TMP/$p" "$DEST/$p"; done
echo "copied to $DEST"
