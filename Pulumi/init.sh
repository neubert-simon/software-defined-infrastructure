#!/bin/bash

set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ $# -ne 1 || ! $1 =~ ^(1[9]|2[0-9]|3[0-9])\.\ .+$ ]]; then
    echo "Please enter the exercise name as an argument and try again."
    exit 1
fi

if [[ ! -d "./Components/sdks/dns" ]]; then
  cd "Components"
  pulumi package add terraform-provider hashicorp/dns
  cd -
fi

EX=$1
PROJECT=$(printf '%s' "$EX" | sed -E 's/^[0-9]+\. *//' | perl -pe 's/-/ /g; s/\s+(\w)/\U$1/g; s/\s+//g; s/^(.)/\l$1/')
TEMPLATE_DIR="$PWD/Templates/Workspace"
ROOT_POM="$PWD/pom.xml"

echo "Creating Pulumi project \"$EX\""
mkdir "$EX"
cd "./$EX"

pulumi new "$TEMPLATE_DIR" \
    --secrets-provider=passphrase \
    -n="$PROJECT" \
    -d="$EX" \
    -g \
    -y

mv "src/main/java/project" "src/main/java/${PROJECT}"

EX="$EX" perl -i -pe 's|^(\s*)</modules>|$1    <module>$ENV{EX}</module>\n$1</modules>|' "$ROOT_POM"