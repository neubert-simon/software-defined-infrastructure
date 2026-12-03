#!/bin/bash

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

set -a
source ./Templates/.env
set +a

if [[ $# -gt 1 ]]; then
    echo "Usage: $0 [20-39]" >&2
    exit 1
fi

if [[ $# -eq 1 && ! $1 =~ ^[23][0-9]$ ]]; then
    echo "Error: Argument must be a number between 20 and 39." >&2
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

# Run terraform destroy in matching directories
for directory in "${directories[@]}"; do
    terraform -chdir="$directory" destroy -auto-approve
done