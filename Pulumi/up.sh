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

envArgs=(--secret "hcloud:token=${HCLOUD_TOKEN:?HCLOUD_TOKEN must be set}")

[[ -n "${AUTHORIZED_KEY_FILE:-}" ]] && envArgs+=(--plaintext "AUTHORIZED_KEY_FILE=$AUTHORIZED_KEY_FILE")
[[ -n "${DNS_SECRET:-}" ]]          && envArgs+=(--secret "DNS_SECRET=$DNS_SECRET")
[[ -n "${DNS_SERVER:-}" ]]          && envArgs+=(--plaintext "DNS_SERVER=$DNS_SERVER")
[[ -n "${DNS_ZONE:-}" ]]            && envArgs+=(--plaintext "DNS_ZONE=$DNS_ZONE")
[[ -n "${DNS_KEY_NAME:-}" ]]        && envArgs+=(--plaintext "DNS_KEY_NAME=$DNS_KEY_NAME")
[[ -n "${DNS_KEY_ALGORITHM:-}" ]]   && envArgs+=(--plaintext "DNS_KEY_ALGORITHM=$DNS_KEY_ALGORITHM")

pulumi install
pulumi stack select dev --create --secrets-provider passphrase
pulumi config set-all "${envArgs[@]}"
pulumi up -y

echo "Don't forget to run ./destroy.sh or call pulumi destroy!"