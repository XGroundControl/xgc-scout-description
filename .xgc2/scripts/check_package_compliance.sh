#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
set -euo pipefail
cd "$(dirname "$0")/../.."
export LC_ALL=C PYTHONDONTWRITEBYTECODE=1
meta=.xgc2/product.yml
test "$(awk '/^version:/ {print $2}' "$meta")" = '0.4.10-4'
grep -Fxq '    noble: 0.4.10-4' "$meta"
grep -Fxq 'id: xgc-ros-jazzy-scout-description' "$meta"
grep -Fxq '  repository: XGroundControl/xgc-scout-description' "$meta"
grep -Fxq '  ref: jazzy' "$meta"
grep -Fxq '  distro: jazzy' "$meta"
grep -Fxq '  distribution: noble' "$meta"
grep -Fxq 'kind: ros2-apt' "$meta"
grep -Fxq '  - ros-jazzy-xgc-scout-description' "$meta"
grep -Fxq '  - ros-jazzy-urdf' "$meta"
grep -Fq '<name>scout_description</name>' package.xml
grep -Fq '<buildtool_depend>ament_cmake</buildtool_depend>' package.xml
test -s NOTICE
test -s MODEL_ASSET_NOTICE.md
test -s LICENSE
test -s LICENSES/CC-BY-NC-4.0.txt
test -s LICENSES/LicenseRef-XGC-NonCommercial-1.0.txt
sha256sum --check --quiet ASSET_SHA256SUMS
python3 -m unittest discover -s test -v
