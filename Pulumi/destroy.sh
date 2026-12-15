#!/bin/bash

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

set -a
source ./Templates/.env
set +a

if [[ $# -gt 1 ]]; then
    echo "Usage: $0 [37-39]" >&2
    exit 1
fi

if [[ $# -eq 1 && ! $1 =~ ^[3][7-9]$ ]]; then
    echo "Error: Argument must be a number between 37 and 39." >&2
    exit 1
fi

# Determine directory pattern
if [[ $# -eq 0 ]]; then
    pattern="[0-9][0-9]"
else
    pattern="$1"
fi

# Prevent unmatched glob patterns from being treated as paths
shopt -s nullglob

directories=(./$pattern.[[:space:]]*/)

if [[ ${#directories[@]} -eq 0 ]]; then
    echo "Error: No matching directories found." >&2
    exit 1
fi

# Run pulumi destroy in matching directories
for directory in "${directories[@]}"; do
    cd "$directory"
    pulumi config set --secret hcloud:token "$HCLOUD_TOKEN"
    pulumi destroy -y --remove
    cd -
done