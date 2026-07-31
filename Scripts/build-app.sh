#!/bin/zsh
set -euo pipefail

project_root="${0:A:h:h}"
cd "$project_root"

xcodegen generate
xcodebuild \
  -project CodexFuelGauge.xcodeproj \
  -scheme CodexFuelGauge \
  -configuration Release \
  -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  build

echo "Built: $project_root/DerivedData/Build/Products/Release/CodexFuelGauge.app"
