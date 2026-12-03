#!/bin/bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

EX=$1

if ! [[ $EX =~ ^[0-9]+$ && $EX -ge 20 && $EX -le 39 ]]; then
  echo "Please provide the exercise number (20-39) as a positional parameter to this script."
  exit 1
fi

set -a
source ./Templates/.env
set +a

cd "$(dirname "$0")"
cd "${EX}. "* || exit 1

terraform init
terraform apply -auto-approve

echo "Don't forget to run ./destroy.sh or call terraform destroy!"