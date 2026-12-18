# Prerequisites

To follow the solutions provided, please ensure the following prerequisites are met:

## Pulumi

- [Install Pulumi v3.280.0 or higher](https://www.pulumi.com/docs/install)
- [Install the Java SE Development Kit 25.0.5.1 or higher](https://www.oracle.com/ae/java/technologies/downloads/#java27)
- [Install Maven](https://maven.apache.org/install.html) 
- Update `Templates/.env.template` and rename it to `.env`

## Quick Start

- Install dependencies:

```bash
sudo apt install openjdk-25-jdk-headless
sudo apt install maven
curl -fsSL https://get.pulumi.com | sh
  ```

- Check if the exercise requires environment variables to be set via an `.env.template` file in the exercise directory
- Run `Pulumi/up.sh` and provide the exercise number as an argument