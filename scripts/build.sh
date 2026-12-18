#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
xcodebuild \
  -project SpriteKitShaders.xcodeproj \
  -scheme SpriteKitShaders \
  -configuration Debug \
  -destination 'platform=macOS' \
  build
