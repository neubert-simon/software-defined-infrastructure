# Components

Templates can be found in the `Pulumi/Components` directory:

```
.
├── README.md
├── mkdocs
└── Pulumi
    ├── Components
    ├── ...
    └── ...
```

Components have been written to be used across multiple exercises.
Since the scope of Pulumi exercises is reduced compared to the Terraform exercises, code shared between the exercises is
not as abstract and modular as it might be in a production setting.

The necessary functions have been written very close to the specific requirements, and don't always check for every
possible edge case.
One such example is the handling of strictly unique instances of objects based on server names.
Multiple resource factories that must have a unique name for the resources they create base the resource name on a
provided server name.
A real production component might use a mechanism to ensure strict uniqueness of every argument.
It was decided to omit checks of this kind, since each exercise is self-contained, and they do not represent a real
production environment.
Employing mechanisms to verify strict uniqueness, or existence and readability of every resource needed for the solution
would unnecessarily clutter the source code.

Factories return instances of resources they create.
These return values are not always strictly necessary, since instantiating the objects already causes Pulumi to create
the corresponding infrastructure. This is known, but the methods were written this way in case attributes of the created
resources would be needed in future exercises after instantiation.

## Cloud-Init

The Cloud-Init component provides a factory for _cloud-init_ configurations.
It exposes one method that generates a String containing the configuration contents.
This method takes an input stream, which should result from the accessing a file called `cloud-config.yaml` from the
classpath.
This method is very rigid, but was not written to be more abstract, since every exercise only requires reading at most
one user-defined _yaml_. The method interpolates provided values into the template.

To learn more about the code, visit:

- [Javadoc - Cloud-Init](../javadoc/components/cloudInit/package-summary.html)

## DNS

The DNS component provides a factory for A-record instances.
It must be instantiated with the DNS provider information, which will be used when creating the DNS records.
The factory has one method that creates a new IP resource based on the server name and provided IP address.

To learn more about the code, visit:

- [Javadoc - DNS](../javadoc/components/dns/package-summary.html)

## Firewall

The Firewall component provides a factory with one method to create default firewall rules.

### Default Rules

The Enumeration exposes lists default firewall rules that can be used with the factory.

### Rule Factory

The sole factory method creates default rule argument based on the provided set of rules.

To learn more about the code, visit:

- [Javadoc - Firewall](../javadoc/components/firewall/package-summary.html)

## Server

The Server component provides a factory for IP addresses that can be assigned to servers.
This is handy for exercises that require the IP addresses of servers to be known ahead of server creation, e.g. for
_cloud-init_ configurations.

### Default Server Configuration

All exercises create at least one server instance.
To make server creation easier, default values for Hetzner servers have been provided as an Enumeration.
The Enum also provides a static helper method that creates a Server-Argument Builder with the default values preloaded.

### IP Service

Some exercises require the creation of IP address resources.
The exercises only call for IPv4 addresses that need to be assigned to servers.
For this reason, only one method to create these resources is provided.
It creates an IPv4 PrimaryIP object based on a provided server name.

To learn more about the code, visit:

- [Javadoc - Server](../javadoc/components/server/package-summary.html)

## SSH

The SSH component provides a factory that allows creation of SSH-key resources.
It only provides one method, which allows key-creation based on a public key file.
Since the exercises don't call for more complex or modular creation logic, key-creation through other avenues has been
omitted.

To learn more about the code, visit:

- [Javadoc - SSH](../javadoc/components/ssh/package-summary.html)