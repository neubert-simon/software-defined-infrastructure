# Scripts

## Init script (_init.sh_)

The script _inits.sh_ was written to facilitate easy module creation.
It creates an exercise directory, copies the .env file and template Terraform code, and runs `terraform init` in the
newly created directory:

```
.
├── README.md
├── mkdocs
└── Terraform
    ├── init.sh
    └── ...
```

## Apply script (_apply.sh_)

A script to prepare the shell and call `terraform apply` is provided in the _Terraform_ directory:

```
.
├── README.md
├── mkdocs
└── Terraform
    ├── apply.sh
    └── ...
```

It can be called with any exercise number as a command line argument.
The script will source the `.env` file in the directory of the provided exercise number and call both `terraform init`
and `terraform apply` from inside the directory.

The script was written to make the exercise results easily reproducible from the course work home directory
(_Terraform_).

## Destroy script (_destroy.sh)

A script to run `terraform destroy` from any directory.
Pass the exercise number to run the command in one specific directory, or invoke it without an argument to run
`terraform destroy` in every exercise directory.
The latter will fail if `terraform init` hasn't been run in every exercise directory.