# Troubleshooting

## Java Mismatch

Ensure your system has not only the Java runtime environment installed, but also a JDK.
Maven requires the `javac` compiler to be present on the system for its build process.

Make sure you have Java language version 25 or higher set up for the project. 

## DNS SDK

The `up.sh` script attempts to install the DNS SDK if it is not present already.
The installation has failed once during test runs on fresh machines with different operating systems.

If issues relating to the SDK arise, try manually installing it into the `Components` directory with:

```bash
pulumi package add terraform-provider hashicorp/dns
```

The files should be installed alongside the `src` directory:

<img src="img/1.dns.png" style="max-height: 7lh">

## Manual Execution

It is strongly recommended to use the `up.sh` shell script to verify the submitted solutions.
If you elect to run the solutions manually, make sure to follow the same steps taken by the script:

- Install the DNS SDK **into the `Components` directory**:
```terraform
pulumi package add terraform-provider hashicorp/dns
```
- Source `Templates/.env`
- Install the `Components` module:

```bash
mvn clean install -pl Components -am
```

- Source the **project .env** file
- Run `pulumi install`
- Create a stack called **dev**:
```bash
pulumi stack select dev --create --secrets-provider passphrase
```

- Set all environment variables:

```bash
pulumi config set-all ...
```

