#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-XGC-NonCommercial-1.0
set -euo pipefail
cd "$(dirname "$0")/../.."
export LC_ALL=C PYTHONDONTWRITEBYTECODE=1
meta=.xgc2/product.yml
test "$(awk '/^version:/ {print $2}' "$meta")" = '0.4.10-19'
grep -Fxq '    focal: 0.4.10-19' "$meta"
grep -Fxq 'id: xgc-ros-noetic-scout-description' "$meta"
grep -Fxq '  repository: XGroundControl/xgc-scout-description' "$meta"
grep -Fxq '  ref: noetic' "$meta"
grep -Fxq '  distro: noetic' "$meta"
grep -Fxq '  distribution: focal' "$meta"
grep -Fxq 'kind: ros1-apt' "$meta"
grep -Fxq '  - ros-noetic-xgc-scout-description' "$meta"
grep -Fxq '  - ros-noetic-urdf' "$meta"
grep -Fq '<name>scout_description</name>' package.xml
grep -Fq '<buildtool_depend>catkin</buildtool_depend>' package.xml
test -s NOTICE
test -s MODEL_ASSET_NOTICE.md
test -s LICENSE
test -s LICENSES/CC-BY-NC-4.0.txt
test -s LICENSES/LicenseRef-XGC-NonCommercial-1.0.txt
sha256sum --check --quiet ASSET_SHA256SUMS
python3 -m unittest discover -s test -v
