#!/bin/bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ $# -ne 1 || ! $1 =~ ^(1[9]|2[0-9]|3[0-9])\.\ .+$ ]]; then
    echo "Please enter the exercise name as an argument and try again."
    exit 1
fi

EX=$1
echo "Creating Terraform project \"$EX\""

mkdir -p "$EX/templates"

cp -R Templates/. "./$EX/"

find "./$EX" -type f -name '*.template' ! -name 'config.auto.tfvars.template' | while IFS= read -r file; do
    mv "$file" "${file%.template}"
done

cd "./$EX"

terraform init