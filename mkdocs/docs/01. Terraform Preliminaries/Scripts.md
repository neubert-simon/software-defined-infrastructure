# Scripts

## Init Script (_init.sh_)

The script _inits.sh_ was written to facilitate easy module creation.
It creates an exercise directory, copies the .env file and template Terraform code, and runs `terraform init` in the
newly created directory:

## Apply Script (_apply.sh_)

A script to prepare the shell and call `terraform apply` is provided in the _Terraform_ directory:

It can be called with any Terraform exercise number as a command line argument.
The script will source the `.env` file in the directory of the provided exercise number and call both `terraform init`
and `terraform apply` from inside the directory.

The script was written to make the exercise results easily reproducible from the course work home directory
(_Terraform_).

## Destroy Script (_destroy.sh)

A script to run `terraform destroy` from any directory.
Pass the exercise number to run the command in one specific directory, or invoke it without an argument to run
`terraform destroy` in every exercise directory.
The latter will fail if `terraform init` hasn't been run in every exercise directory.

## Locking Script (_lock.sh_)

A script to lock Terraform provider information in the `.terraform.lock.hcl` files inside each directory.
This script was used to make the documented results verifiable on multiple platforms.
It ensures the used provider versions are available for multiple platforms.
It **does not guarantee** that the solutions will work on every platform the binaries have been pulled for.
Exercise solutions were last executed on macOS 27 Golden Gate 27.0.1 (26A434) to confirm every solution was still
functional before the submission was made.