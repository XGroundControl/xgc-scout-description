#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
set -eo pipefail
source /opt/ros/melodic/setup.bash
set -u
full='/opt/ros/melodic/share/scout_description'
test "$(dpkg-query -W -f='${Version}' ros-melodic-xgc-scout-description)" = '0.4.10-5'
test "$(rospack find scout_description)" = "$full"
cd "$(dirname "$0")/../.."
doc='/usr/share/doc/ros-melodic-xgc-scout-description'
test -s "$doc/copyright"
test -s "$full/urdf/scout_visual.urdf"
for name in NOTICE LICENSE MODEL_ASSET_NOTICE.md LICENSES/*.txt; do
  cmp "$name" "$full/$name"
done
cmp <(for name in NOTICE MODEL_ASSET_NOTICE.md LICENSE LICENSES/*.txt; do
  printf '\n===== %s =====\n\n' "$name"
  cat "$name"
  printf '\n'
done) "$doc/copyright"
cmp ASSET_SHA256SUMS "$full/ASSET_SHA256SUMS"
cd "$full"
sha256sum --check --quiet ASSET_SHA256SUMS
