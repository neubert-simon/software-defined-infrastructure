# Troubleshooting

This section chronicles common issues encountered while working on the submissions that are too general to explain every
time in any given solution.

## Operating System Differences

Solutions were produced on `OS X`. Operating System differences may lead to solutions not working right out of the box
without adjustments.

### File Paths

If file paths seem to be incorrect, check if your operating system expects different characters delineating inodes or if
escape sequences differ.

### Dependency Lock Files

Lock files have been committed to version control, since they contain the provider versions used when the exercise
solutions were submitted.
This was done to document with which version solutions were functional, in case a later release breaks the provided
source code.

Applying the _Terraform_ configurations should pull the provider version from the lock files:

<img src="img/providers.png" style="max-height: 10lh">

If you are using a different operating system or are installing providers from a custom source, the lock files may cause
problems. The lock files have been populated with checksums for multiple major operating system versions. If you still
encounter
problems check if your operating system was omitted:

```bash
terraform providers lock \
  -platform=windows_amd64 \
  -platform=linux_amd64 \
  -platform=linux_arm64 \
  -platform=darwin_amd64 \
  -platform=darwin_arm64
```

If you wish to run the submitted code with the most recent available provider versions, run `terraform init -upgrade`.

To read more, visit:

- [HashiCorp - Dependency Lock Files](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [HashiCorp - terraform providers lock command](https://developer.hashicorp.com/terraform/cli/commands/providers/lock#specifying-target-platforms)

## Package Management

Please ensure your installed Terraform package is at least version _1.17.0_ or higher.
Package manager like `apt` may not pull the latest version of Terraform.
Add the official HashiCorp source for the latest version of Terraform to your package manager and update to the latest
version if your installation is outdated:

- [HashiCorp - Install Terraform via Package Manager](https://developer.hashicorp.com/terraform/install#linux)