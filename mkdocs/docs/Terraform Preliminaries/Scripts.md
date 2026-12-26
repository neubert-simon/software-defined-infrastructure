# Scripts

The shell scripts can be found in the `Terraform` directory:

```
.
├── README.md
├── mkdocs
└── Terraform
    ├── init.sh
    ├── apply.sh
    ├── destroy.sh
    ├── lock.sh
    └── ...
```

## Init Script (_init.sh_)

The script _inits.sh_ was written to facilitate easy module creation.
It creates an exercise directory, copies the .env file and template Terraform code, and runs `terraform init` in the
newly created directory. Assume this script was used to create each exercise directory. The documentation will mention
which alteration to the templates are necessary for each solution after running _init.sh_ (or copying the templates).

## Apply Script (_apply.sh_)

A script to prepare the environment and call `terraform apply` is provided in the _Terraform_ directory.

It can be called with any Terraform exercise number as a command line argument.
The script will source the `.env` file in the `Templates` directory and call both `terraform init`
and `terraform apply -auto-approve` from inside the exercise directory.

The script was written to make the exercise results easily reproducible from the course work home directory
(_Terraform_).

## Destroy Script (_destroy.sh)

A script to run `terraform destroy` from any directory.
Pass the exercise number to run the command in one specific directory, or invoke it without an argument to run
`terraform destroy` in every exercise directory.
The script will fail if `terraform init` hasn't been run in every exercise directory it is being applied to beforehand.

## Locking Script (_lock.sh_)

A script to lock Terraform provider information in the `.terraform.lock.hcl` files inside each directory.

This script was used to make the documented results verifiable on multiple platforms.
It **does not guarantee** that the solutions will work on every platform the binaries have been pulled for.
Exercises were last executed on `macOS 27 Golden Gate 27.0.1 (26A434)` on December 18th, 2026 to confirm every solution
was still functional before the submission was made.