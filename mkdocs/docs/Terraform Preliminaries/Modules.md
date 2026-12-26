# Modules

Modules can be found in the `Terraform/Modules` directory:

```
.
├── README.md
├── mkdocs
└── Terraform
    ├── Modules
    ├── ...
    └── ...
```

This section details all common modules used across multiple exercises.
Different modules have been created in the `Modules` directory, which instantiate resources, generate files and provide
_outputs_ that are used throughout the projects.
To learn more, visit:

- [HashiCorp - Modules](https://developer.hashicorp.com/terraform/language/modules)
- [HashiCorp - Outputs](https://developer.hashicorp.com/terraform/language/values/outputs)

## Conf

This module was created to provide a centralized repository for common configuration values.
These values could have been set via variables, but since they are used in almost every exercise, the decision was made
to expose them through a module.

The file `config.tf.template` contains commonly used values.
Update `config.tf.template` with your desired values and rename it to `config.tf` **before running `terraform apply`**
for any exercise.

### Authorized keys

If you wish to add an SSH-key, it is sufficient to add it to the `authorizedKeys` output directive.
It will be applied to all exercise solutions using it:

```terraform
output "authorizedKeys" {
  description = "List of authorized users' public ssh keys"
  type = map(string)
  value = {
    KEY_NAME = PUBLIC KEY AS STRING
  }
}
```

To learn how to utilize maps, visit:

- [HashiCorp - Terraform Types and Values](https://developer.hashicorp.com/terraform/language/expressions/types#map)

### Default user

You may change the username for authorized users on the servers. The default value is `devops`:

```terraform
output "loginUserName" {
  description = "Login user's name with admin privileges"
  type        = string
  value       = "devops"
}
```

### _bin_ Directory

To execute generated shell scripts from any location on your file system, the exercises create them in the user
specified
`bin` directory. You may supply any directory on your `$PATH`:

```terraform
output "bin" {
  description = "Local user bin directory"
  type        = string
  value       = "ADD YOUR bin DIRECTORY OR ANY DIRECTORY ON YOUR PATH HERE (ensure Terraform can write to the directory)"
}
```

**Note**:
> If you wish to choose a location for the scripts that isn't known to your machine via `$PATH`, take care to invoke the
> generated scripts like you would any regular shell script (`./`).

To learn more, visit;

- [The Linux Documentation Project - PATH](https://www.linfo.org/path_env_var.html)
- [The Linux Foundation - /bin](https://refspecs.linuxfoundation.org/FHS_3.0/fhs/ch03s04.html)

### Private-key file

The submitted solutions require the user to specify the private key file that SSH connections will be established with.
Add the **filepath** to the key-file:

```terraform
output "pk" {
  description = "Private key file location for ssh wrapper scripts"
  type        = string
  value       = "YOUR PRIVATE KEY FILE LOCATION HERE"
}
```

### E-Mail

Exercise solutions that generate certificates require an E-Mail to be set.
Add your E-Mail address to the corresponding output directive:

```terraform
output "email" {
  description = "E-Mail for certificate creation"
  type        = string
  value       = "YOUR E-MAIL HERE"
}
```

### Example Usage

To use this module, instantiate it first, then access it via the `module` keyword:

```terraform
module "config" {
  source = "../Modules/Conf"
}

module "ssh_wrapper" {
  source = "../Modules/SshKnownHosts"
  ...
  bin    = module.config.bin
  user   = module.config.loginUserName
```

## Firewall

The `Firewall` module creates a firewall dynamically based on a list of rules it is instantiated with:

```terraform
resource "hcloud_firewall" "firewall" {
  name = "dynamic_firewall"

  dynamic "rule" {
    for_each = {
      for name in var.rules : name => local.firewall_rules[name]
    }
    content {
      description = rule.value.description
      direction   = rule.value.direction
      protocol    = rule.value.protocol
      port        = rule.value.port == "icmp" ? null : rule.value.port
      source_ips  = rule.value.source_ips
    }
  }
}
```

To learn more, visit:

- [Terraform Registry - hcloud_firewall](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/firewall)
- [HashiCorp - Dynamic Blocks](https://developer.hashicorp.com/terraform/language/expressions/dynamic-blocks)

The rule names are passed in via variable (declared in `variables.tf`) when the module is instantiated:

```terraform
variable "rules" {
  description = "List of names of the firewall rules to apply"
  type = set(string)
}
```

The file `rules.tf` contains common firewall rules, which are used for dynamic rule creation in `main.tf`.
One example of a common firewall rule (_SSH-Traffic via Port 22_) inside `rules.tf`:

```terraform
locals {
  firewall_rules = {
    ssh = {
      description = "Allow SSH"
      direction   = "in"
      protocol    = "tcp"
      port        = "22"
      source_ips = ["0.0.0.0/0", "::/0"]
    }
    ...
```

Possible values for the firewall rules are:

```
SSH, HTTP, HTTPS, ICMP
```

To learn more about locals, visit:

- [HashiCorp - Locals](https://developer.hashicorp.com/terraform/language/values/locals)

The firewall resource that gets created upon module instantiation is accessible via its ID through the `output`
directive:

```terraform
output "firewallID" {
  description = "The ID of the firewall instance"
  type        = string
  value       = hcloud_firewall.firewall.id
}
```

### Example Usage

Instantiate the module with the desired firewall rules:

```terraform
module "firewall" {
  source = "../Modules/Firewall"
  rules = ["ssh", "http"]
}
```

Attach the firewall to a server:

```terraform
resource "hcloud_server" "g01" {
  ...
  firewall_ids = [module.firewall.firewallID]
```

## Hetzner

Most exercises utilize _cloud-init_ to configure SSH (see [SSH module](#ssh)).

The Hetzner service generates an E-Mail with the root password if no SSH keys are provided via _Terraform_.
It doesn't provide a mechanism to disable this behavior, nor is it possible to convey that root login via password will
be disabled through _cloud-init_.
For this reason, this module creates an SSH key resource that can be added to the server to prevent the E-Mail, even
though it isn't used to log in as `root` in most circumstances:

```terraform
resource "hcloud_ssh_key" "sshKeys" {
  for_each   = module.config.authorizedKeys
  name       = each.key
  public_key = each.value
}
```

Access the key IDs via the `output` directive below:

```terraform
output "authorizedKeys" {
  description = "List of authorized key IDs"
  value       = [for key in hcloud_ssh_key.sshKeys : key.id]
}
```

### Example Usage

Instantiate the module with your _hcloud_-Token, and use the `authorized_keys` output during server creation:

```terraform
module "hetzner" {
  source       = "../Modules/Hetzner"
  hcloud_token = var.hcloud_token
}

resource "hcloud_server" "g01" {
  ...
  ssh_keys = module.hetzner.authorizedKeys
```

## Server

The file `output.tf` contains common server attributes:

- A **default server name** (based on the group name of the submitting party)
- A **default image** (`Debian 13`)
- A **default server type** (`cx23`, the cheapest kind)
- A **default server location** (`nbg1` - Nuremberg, Germany)

Below is an example of such an `output` directive:

```terraform
output "serverType" {
  description = "The cheapest server Type (cx23)"
  value       = "cx23" // Use cpx02 if cx23 is unavailable
}

```

The choice was made to reference these exposed values beyond exercise 20 rather than letting the user provide the
parameters in each exercise through variables.
This was done for the following reasons:

- **Less cluttered _variables.tf_ files**<br>
  Server creation is done with the same parameters in the majority of exercise solutions.
  Having these variables present in every solution separately doesn't demonstrate a new solution approach.
- **Avoid the need to pass variables or create a `config.auto.tfvars` file each time**<br>
  The user won't have to pass the same values or create an auto-configuration file every time they wish to verify a
  solution.
- **Centralized management**<br>
  Any changes to the default server configuration can be made in one place and still apply to all solutions.
  It is more practical to change the type for all solutions instead of having to manually alter each configuration, If
  for example a certain server type were to become unavailable.

To read more about server configuration, visit:

- [Terraform Registry - hcloud_server](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/server.html)

### Example Usage

These attributes have been added to the default server resource present
in `Templates/main.tf.template`:

```terraform
resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation
}
```

## CloudInit

This module was created to allow merging of _cloud-init_ configurations.

It utilizes the `cloudinit` data source by _HashiCorp_ to merge multiple configurations that should be run by
_cloud-init_, which is defined in `providers.tf`:

```terraform
terraform {
  required_providers {
    cloudinit = {
      source = "hashicorp/cloudinit"
    }
  }
}
```

To learn more, visit:

- [HashiCorp - cloudinit Data Source](https://registry.terraform.io/providers/hashicorp/cloudinit/latest/docs/data-sources/config)
- [cloud-init - Merging](https://docs.cloud-init.io/en/latest/reference/merging.html#)

Instantiating the module requires a list of string.
The `configs` variable is defined in `variables.tf`:

```terraform
variable "configs" {
  type = list(string)
  description = "Ordered list of cloud-init configurations"
}
```

The module dynamically combines the provided content into a valid _cloud-init_ config via the `cloudinit-config` data
source:

```terraform
data "cloudinit_config" "configs" {
  gzip          = false
  base64_encode = false

  dynamic "part" {
    for_each = var.configs

    content {
      content    = part.value
      merge_type = "list(append)+dict(no_replace,recurse_list)"
    }
  }
}
```

The module outputs the resulting _cloud-init_ config, as is defined in `output.tf`:

```terraform
output "user-data" {
  value = data.cloudinit_config.configs.rendered
}
```

### Example Usage

Instantiate the module and pass the string content of one or multiple valid configurations as a list via the `configs`
variable:

```terraform
module "cloud-init" {
  for_each = local.servers
  source   = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[each.key],
    templatefile("templates/hosts.yaml", {
      hosts = tomap({
        for name, server in local.servers :
        server.ip => server.commonName
      })
    }),
    each.value.template
  ]
}
```

## SSH

This module was added as part of the solution
for [Ex. 25 - A module for ssh host key handling](../25.%20A%20module%20for%20ssh%20host%20key%20handling/1.%20Solution.md),
and subsequently adapted to work with a list of servers.
It has been in use for most exercises following no. 25.

The `SSH` module creates a _cloud-init_ configuration for the default SSH configuration with the following setup:

- Disable root login
- Disable password authentication
- Set up an authorized user with sudo privileges (default: `devops`)
- Set up authorized keys for the aforementioned user
- Create and expose an SSH key-pair (to be used with e.g. [SshKnownHosts](#sshknownhosts))

### Example Usage

Instantiate the module, providing a set of the server names SSH-configs should be created for:

```terraform
module "ssh" {
  source = "../Modules/SSH"
  serverNames = toset([local.gateway, local.internal])
}
```

Use the configs in conjunction with the `CloudInit` module, to create combined configurations for the servers:

```terraform
module "cloud-init" {
  for_each = local.servers
  source   = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[each.key],
    ...
```

## SshKnownHosts

This module was added as part of the solution
for [Ex. 25 - A module for ssh host key handling](../25.%20A%20module%20for%20ssh%20host%20key%20handling/1.%20Solution.md#sshknownhosts).
It has been in use for most exercises following no. 25.

The `SshKnownHosts` module creates wrappers for the SSH and SCP commands.

It creates three local files per server:

1. `known_hosts`<br>
   A _known_hosts_ file will be created in the `gen` directory of the calling module.
   This file contains the server's IP and public key.

2. `ssh` wrapper<br>
   A wrapper script for _ssh_ will be created in your `bin` directory.
   It uses the `known_hosts` file to avoid a host key verification failure.

3. `scp`wrapper<br>
   A wrapper script for _scp_ will be created in your `bin` directory.
   It uses the `known_hosts` file to avoid a host key verification failure.

### Example Usage

Instantiate the module with the following:

- The absolute path to the exercise module directory (for the script to place generated files in relatively)
- The user's `bin` directory
- The desired login username
- The private key file the scripts should use to authenticate with
- A map containing server information mapped by the server name:
    - The public key of the host (for the _known_hosts_ files)
    - The common name (or IP) address of the target machine


```terraform
module "ssh_wrapper" {
  source = "../Modules/SshKnownHosts"

  moduleDir        = abspath(path.module)
  bin              = module.config.bin
  user             = module.config.loginUserName
  user_private_key = module.config.pk
  servers = {
    (hcloud_server.gateway.name) = {
      publicKey  = module.ssh.host_public_keys[local.gateway]
      commonName = one(module.dns.common_names[hcloud_server.gateway.ipv4_address])
    }
  }
}
```


## DNS

This module was created to outsource common DNS record creation logic as part
of [solution 30](../30.%20Creating%20a%20host%20with%20corresponding%20DNS%20entries/1.%20Solution.md#dns-module).

It creates `A` and `CNAME` records based on provided input and outputs all A-record common names mapped to their
respective IP.

### Example Usage

Set up the DNS provider with variables the user provides:

```terraform
provider "dns" {
  update {
    server        = var.dnsServer
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}
```

Pass the information for the records that should be created when instantiating the module:
Provide A-records as a map, and C-Name records as a list of objects:

```terraform
module "dns" {
  source = "../Modules/DNS"

  a_records = tomap({
    "apex" = {
      zone      = var.zone
      name      = null
      addresses = [hcloud_server.g01.ipv4_address]
      ttl       = var.ttl
    }
    "host" = {
      zone      = var.zone
      name      = var.serverName
      addresses = [hcloud_server.g01.ipv4_address]
      ttl       = var.ttl
    }
  })
  cname_records = [
    {
      aliases = setsubtract(var.serverAliases, toset([var.serverName]))
      zone    = var.zone
      cname   = var.serverName
      ttl     = var.ttl
  }]
}
```