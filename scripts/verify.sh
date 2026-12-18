#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
./scripts/lint.sh
./scripts/build.sh
./scripts/test.sh
echo "verify: ok"
