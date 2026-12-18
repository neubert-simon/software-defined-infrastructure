# Course work for 113475 Software Defined Infrastructure

This documentation is meant to supplement the submitted code for
the [Software defined Infrastructure lecture exercises](https://medieninformatik.cloud/sdi__listOfExercises__.html).

## Exercise solutions

All solutions are documented and can be navigated to via the sidebar to the left.
There is a page for each exercise, containing entries which detail the exercise description, document the implemented
solution, and a verification of the intended results.

Before viewing the solutions, it is advisable to read through
the Preliminaries sections.
They contain information that details how to set up the project files to replicate the results with the provided
solutions.

Solutions have not been created to be executable concurrently. Please destroy all infrastructure created by an exercise
before moving on to the next.

### Documentation Structure

- The **task pages** log the exercise descriptions as well as the introduced topics and related literature.
- The **solution pages** have been written in a matter that can be followed along
- The **result pages** document the exercise results during creation of the submissions.
  If exercises build on each other, previous solution approaches are presumed to be known and won't be rehashed in
  detail for each individual exercise.

Solutions were produced on `OS X`. Operating System differences may lead to solutions not working right out of the box
without adjustments (e.g. differences in file path semantics, etc.).
If there are problems, consider the Troubleshooting Guides.

## Prerequisites

To follow the solutions provided, please ensure the following prerequisites are met:

### General

- [Generating SSH Key-Pair](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)
- [Hetzner Signup](https://accounts.hetzner.com/signUp)
    - [Generating an API Token](https://docs.hetzner.com/cloud/api/getting-started/generating-api-token/)

### Terraform

More details are available in the Preliminaries subsections, but here is a checklist to ensure you meet the most minimal
setup necessary to run the provided solutions:

- [Install Terraform 1.17.0 or higher](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)
- Update `Modules/Conf/config.tf.template` and rename it to `config.tf`
- Update `Templates/.env.template` and rename it to `.env`

#### Quick Start

- Run `Terraform/apply.sh` and provide the exercise number as an argument

### Pulumi

- [Install Pulumi](https://www.pulumi.com/docs/install)
- [Install Java JDK 25.0.5.1 or higher](https://www.oracle.com/ae/java/technologies/downloads/#java27)
- Update `Templates/.env.template` and rename it to `.env`

#### Quick Start

- Run `Pulumi/up.sh` and provide the exercise number as an argument