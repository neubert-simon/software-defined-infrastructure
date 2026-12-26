# Templates

Templates can be found in the `Pulumi/Templates` directory:

```
.
├── README.md
├── mkdocs
└── Pulumi
    ├── Templates
    ├── ...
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
It contains the Java project template populated with variables that get replaced by the `init.sh` shell script.

### Pulumi.yaml

The directory contains the Pulumi template, setting up the Pulumi exercises as Java projects:

```yaml
name: ${PROJECT}
description: ${DESCRIPTION}
runtime: java
config:
  pulumi:tags:
    value:
      pulumi:template: java
template:
  description: SDI exercise template
```

### pom.xml

The `pom.xml` file includes the parent configuration and lists the dependency to the `Components` module:
It contains string templates for the project name, which get interpolated by the `init.sh` script.
The template also configures the exec-maven-plugin, which allows Pulumi to execute the Java application through Maven.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>cloud.hdm-stuttgart.sdi</groupId>
        <artifactId>sdi</artifactId>
        <version>1.0-SNAPSHOT</version>
    </parent>

    <artifactId>${PROJECT}</artifactId>

    <properties>
        <mainClass>${PROJECT}.App</mainClass>
    </properties>

    <dependencies>
        <dependency>
            <groupId>cloud.hdm-stuttgart.sdi</groupId>
            <artifactId>Components</artifactId>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.codehaus.mojo</groupId>
                <artifactId>exec-maven-plugin</artifactId>
                <version>3.0.0</version>
                <configuration>
                    <mainClass>${mainClass}</mainClass>
                </configuration>
            </plugin>
        </plugins>
    </build>

</project>
```

### App.java

The Java template contains the default server configuration.
Since the package gets renamed by the `init.sh` script, the package declaration is handled via string template:

```java
package $

{PROJECT};

import ...

public class App {
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    public static void stack(Context ctx) {
        new Server(
                NAME.value,
                DefaultServerConfig.defaultServerArgs().build()
        );
    }
}
```