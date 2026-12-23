# Prerequisites

To follow the solutions provided, please ensure the following prerequisites are met:

### Terraform

More details are available in the Preliminaries subsections, but here is a checklist to ensure you meet the most minimal
setup necessary to run the provided solutions:

- [Install Terraform 1.17.0 or higher](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)
- Update `Modules/Conf/config.tf.template` and rename it to `config.tf`
- Update `Templates/.env.template` and rename it to `.env`

#### Quick Start

- Install dependencies:
```bash
sudo apt install terraform
```
- Check if the exercise requires custom variable values, i.e. contains a `config.auto.tfvars.template` file
- Run `Terraform/apply.sh` and provide the exercise number as an argument
