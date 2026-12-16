# Templates

Templates can be found in the `Templates` directory:

```
.
├── README.md
├── mkdocs
└── Pulumi
    ├── Templates
    └── ...
    └── ...
```

## .env.template

This template contains common environment variables used in every exercise.
Update the values and rename the file to `.env`.

```dotenv
export PULUMI_ACCESS_TOKEN="adD_your_pulumi_access_token_here"
export PULUMI_CONFIG_PASSPHRASE="add_passphrase_here"
export HCLOUD_TOKEN="add_your_hetzner_api_token_here"
```

There are more `.env.template` files inside the exercise directories containing environment variables specific to the
exercise.
Update those and rename the files to `.env` as well.

## Workspace

This directory contains the template for Java Pulumi exercise projects.
It contains the Java project template populated with variables that get replaced by the `up.sh` shell script.
