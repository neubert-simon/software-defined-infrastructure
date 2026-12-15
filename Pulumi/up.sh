#!/bin/bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

EX=$1

if ! [[ $EX =~ ^[0-9]+$ && $EX -ge 37 && $EX -le 39 ]]; then
  echo "Please provide the exercise number (37-39) as a positional parameter to this script."
  exit 1
fi

set -a
source ./Templates/.env
set +a

mvn install -pl Components -am

cd "${EX}. "* || exit 1

if [ ! -f "./$EX/Pulumi.dev.yaml" ]; then
    pulumi stack init dev --secrets-provider passphrase
fi

pulumi config set --secret hcloud:token "$HCLOUD_TOKEN"

pulumi up -y

echo "Don't forget to run ./destroy.sh or call pulumi destroy!"