#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for dir in "$SCRIPT_DIR"/[0-9][0-9].\ */; do
  [[ -d "$dir" ]] || continue

  echo "Locking providers for $(basename "$dir")..."

  terraform -chdir="$dir" providers lock \
    -platform=windows_amd64 \
    -platform=linux_amd64 \
    -platform=linux_arm64 \
    -platform=darwin_amd64 \
    -platform=darwin_arm64
done

echo "All provider lock files updated successfully."