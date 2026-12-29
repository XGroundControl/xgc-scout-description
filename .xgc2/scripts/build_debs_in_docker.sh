#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
image='ghcr.io/xgc-team/xgc2-images/xgc2-build-focal-ros-noetic:1.0.0@sha256:ee75488c74b360102df4cc7aef5875b5ff6243585feda22b70d5ec12c7c376c5'
work="$root/.work"
out="$root/debs"
while (($#)); do
  case "$1" in
    --work-dir) work="$2" ;;
    --output-dir) out="$2" ;;
    *) echo "Unknown argument $1" >&2; exit 2 ;;
  esac
  shift 2
done
mkdir -p "$work" "$out"
work="$(realpath "$work")"
out="$(realpath "$out")"
scratch="$(mktemp -d "$work/run.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
docker run --rm --network none \
  -v "$root:/src:ro" -v "$scratch:/build" -v "$out:/out" \
  -e DEBIAN_FRONTEND=noninteractive -e "CLIENT=$(id -u):$(id -g)" \
  -e "SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git -C "$root" show -s --format=%ct HEAD)}" \
  --entrypoint /bin/bash "$image" -ec '
    set -eo pipefail
    trap "chown -R $CLIENT /build" EXIT
    source /opt/ros/noetic/setup.bash
    set -u
    umask 022
    cd /build
    cmake /src -DCMAKE_INSTALL_PREFIX=/opt/ros/noetic -DCATKIN_ENABLE_TESTING=OFF
    DESTDIR=/build/dest cmake --build . --target install
    name="$(/src/.xgc2/scripts/package_debs.sh --install-root /build/dest --output-dir /build/debs)"
    dpkg -i "$name"
    /src/.xgc2/scripts/check_installed_packages.sh
    install -m 0644 "$name" /out/
    chown "$CLIENT" "/out/$(basename "$name")"
  '
