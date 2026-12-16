#!/bin/bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

EX=$1

if ! [[ $EX =~ ^[0-9]+$ && $EX -ge 37 && $EX -le 39 ]]; then
  echo "Please provide the exercise number (37-39) as a positional parameter to this script."
  exit 1
fi

if [[ ! -d "./Components/sdks/dns" ]]; then
  cd "Components"
  pulumi package add terraform-provider hashicorp/dns
  cd -
fi

set -a
source ./Templates/.env
set +a

mvn clean install -pl Components -am

cd "${EX}. "* || exit 1

set -a
if [[ -f .env ]]; then
  source ./.env
fi
set +a

pulumi install
pulumi stack select dev --create --secrets-provider passphrase
pulumi config set-all \
  --secret hcloud:token="$HCLOUD_TOKEN" \
  --secret DNS_SECRET="$DNS_SECRET" \
  --plaintext AUTHORIZED_KEY_FILE="$AUTHORIZED_KEY_FILE"
pulumi up -y

echo "Don't forget to run ./destroy.sh or call pulumi destroy!"