#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

fail=0

if [[ ! -f AGENTS.md ]]; then
  echo "lint: missing AGENTS.md" >&2
  fail=1
fi

if [[ ! -f specs/constitution.md ]]; then
  echo "lint: missing specs/constitution.md" >&2
  fail=1
fi

# Disallow accidental secrets-ish filenames in the tree (lightweight).
while IFS= read -r path; do
  echo "lint: suspicious path: $path" >&2
  fail=1
done < <(find . -type f \( -name '.env' -o -name '*.pem' -o -name 'credentials.json' \) \
  ! -path './.git/*' 2>/dev/null || true)

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi

echo "lint: ok"
