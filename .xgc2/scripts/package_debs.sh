#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
ros='jazzy'
model='scout_description'
package='ros-jazzy-xgc-scout-description'
version="$(awk '/^version:/ {print $2; exit}' "$root/.xgc2/product.yml")"
arch="$(dpkg --print-architecture)"
prefix="opt/ros/$ros"
src=''
out=''
while (($#)); do
  case "$1" in
    --install-root) src="$2" ;;
    --output-dir) out="$2" ;;
    *) echo "Unknown argument $1" >&2; exit 2 ;;
  esac
  shift 2
done
test -n "$src" && test -n "$out" || exit 2
test "$version" = "0.4.10-4"
test "${PACKAGE_VERSION:-$version}" = "$version"
test "${ROS_DISTRO:-$ros}" = "$ros"
test "$arch" = amd64 || test "$arch" = arm64
dpkg --validate-version "$version"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
share="$prefix/share/$model"
doc="usr/share/doc/$package"
mkdir -p "$out" "$stage/DEBIAN" "$stage/$doc"
copy_required() {
  local file="$1"
  if [[ ! -e "$src/$file" || -L "$src/$file" ]]; then
    echo "Missing or invalid installed path $file" >&2
    exit 1
  fi
  mkdir -p "$stage/$(dirname "$file")"
  cp -a "$src/$file" "$stage/$file"
}
copy_required "$share"
for index in packages package_run_dependencies parent_prefix_path; do
  copy_required "$prefix/share/ament_index/resource_index/$index/$model"
done
test -s "$stage/$share/package.xml"
test -s "$stage/$share/urdf/scout_visual.urdf"
(
  cd "$stage/$share"
  sha256sum --check --quiet ASSET_SHA256SUMS
)
cd "$root"
for name in LICENSE NOTICE MODEL_ASSET_NOTICE.md LICENSES/*.txt; do
  test -s "$root/$name"
  cmp "$root/$name" "$stage/$share/$name"
  install -Dm0644 "$root/$name" "$stage/$doc/$name"
done
{
  for name in NOTICE MODEL_ASSET_NOTICE.md LICENSE LICENSES/*.txt; do
    printf '\n===== %s =====\n\n' "$name"
    cat "$root/$name"
    printf '\n'
  done
} > "$stage/$doc/copyright"
cat > "$stage/DEBIAN/control" <<EOF
Package: $package
Version: $version
Section: misc
Priority: optional
Architecture: $arch
Conflicts: ros-jazzy-xgc2-scout-description
Replaces: ros-jazzy-xgc2-scout-description
Maintainer: XGroundControl Maintainers <apt@xgroundcontrol.com>
Depends: ros-jazzy-urdf
Description: Scout Mini visual description for ROS Jazzy.
EOF
find "$stage" -type d -exec chmod 0755 {} +
find "$stage" -type f -exec chmod 0644 {} +
deb="$out/${package}_${version}_${arch}.deb"
fakeroot dpkg-deb --build "$stage" "$deb" >/dev/null
printf '%s\n' "$deb"
