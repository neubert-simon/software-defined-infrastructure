# Scripts

## Init script (_init.sh_)

The _init.sh_ script creates exercise modules from the `Templates` directory.
Provide the exercise name as an argument.

It creates an exercise directory, copies the .env file and template Java code via `pulumi new` in the
newly created directory.

## Deploy Script (_up.sh_)

A deployment script that does the following:
  - Installs missing components
  - Sources the general and project environment variables
  - Select or create the stack `dev`
  - Sets the configuration with all known environment variables
  - Runs `pulumi up` to create the infrastructure

It can be called with any Pulumi exercise number as a command line argument.

## Destroy Script (_destroy.sh_)

A script to tear down a previously created infrastructure.
This script destroys the stack by default.

To prevent this, remove the `--remove` flag from this line:
```bash
pulumi destroy -y --remove
```