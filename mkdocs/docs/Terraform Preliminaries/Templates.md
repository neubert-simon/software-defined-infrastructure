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

The templates in this directory contain the skeleton for single server creation.
If you intend to create multiple servers at once, altering the template beyond switching around a few values is
necessary.

### Template Usage in Exercise Solutions

> Assume the [_init.sh_](./Scripts.md#init-script-_initsh_) script was run to create all exercises. If anything was
> altered, the setup section of that
> exercise's solution page will specify which steps were taken. Some template content might not be necessary for every
> exercise, feel free to remove any superfluous code in those cases.

### Creating New Projects

> If you elect not to use the [init.sh](Scripts.md#init-script-_initsh_) script when creating a new module for an
> exercise, you need to manually copy the template files into the exercise directory and remove the `.template` suffix
> (or create your own files).

## .env.template

This template contains the environment variables which are used throughout many solutions. **Change the contents to
contain your secrets. Rename the file to `.env` and source it before attempting to reproduce the documented results**:

```dotenv
export TF_VAR_hcloud_token=add_your_hetzner_api_token_here
export TF_VAR_dns_secret=add_your_dns_secret_here
```

> The _apply.sh_ script automatically sources these variables. Leave them in the `Templates` directory if you intend to
> use the apply script.

To learn more, visit:

- [Dotenv](https://dotenvx.com/docs/env-file/)
- [The Linux Documentation Project - Sourcing a file](https://tldp.org/HOWTO/Bash-Prompt-HOWTO/x237.html)

## main.tf.template

The file `main.tf.template` contains the default server configuration.

It instantiates the module `Modules/CloudInit` and prefills the `configs` variable with the output of the `SSH` module,
since a
solid SSH configuration is useful for most servers:

```terraform
module "cloud-init" {
  source = "../Modules/CloudInit"
  configs = [
    module.ssh.ssh_config[module.server.serverName_g01]
  ]
}
```

Add any additional _cloud-init_ configs above. They get passed to the default server, along with the default values
defined in `Modules/Server`, and the firewall ID of the default firewall:

```terraform
# Set up the default server
resource "hcloud_server" "g01" {
  name        = module.server.serverName_g01
  image       = module.server.serverImage
  server_type = module.server.serverType
  location    = module.server.serverLocation

  firewall_ids = [module.firewall.firewallID]
  ssh_keys = module.hetzner.authorizedKeys

  user_data = module.cloud-init.user-data
}
```

The template also contains code to create a DNS A-record for the default server:

```terraform
module "dns" {
  source = "../Modules/DNS"
  a_records = tomap({
    (module.server.serverName_g01) = {
      zone = var.zone
      name = module.server.serverName_g01
      addresses = [hcloud_server.g01.ipv4_address]
      ttl  = var.ttl
    }
  })
  cname_records = []
}
```

Don't forget to supply authorized keys in `Modules/Conf`!

Read the [Modules Documentation](Modules.md) to learn more about the common modules.

## setup.tf.template

The file `setup.tf.template` sets up the common configuration shared by most exercises.
The configuration in this file will not need much alteration in most cases.
Usually the firewall gets an additional rule added to it, but otherwise the configuration stays mostly unchanged.
Since this code can therefore be considered boilerplate, but can't be elegantly extracted into its own module, it has
been pooled in a separate file.

### Providers

The `hcloud` provider is registered by default, since Hetzner is used in every exercise:

```terraform
terraform {
  required_providers {
    hcloud = {
      source = "hetznercloud/hcloud"
    }
  }
}
```

### Hetzner

The Hetzner API token is set up as well:

```terraform
variable "hcloud_token" {
  description = "Hetzner API token"
  type        = string
  nullable    = false
  sensitive   = true
}

provider "hcloud" { token = var.hcloud_token }
```

### Common Modules

The common modules are instantiated:

```terraform
module "config" { source = "../Modules/Conf" }
module "server" { source = "../Modules/Server" }
module "hetzner" {
  source       = "../Modules/Hetzner"
  hcloud_token = var.hcloud_token
}
```

### Firewall

The `Firewall` module is set up.
There is a placeholder for the firewall rule names, which enables SSH traffic by default:

```terraform
module "firewall" {
  source = "../Modules/Firewall"
  rules = ["ssh"]
}
```

### SSH

The default SSH configuration is loaded. This generates the _cloud-init_ configuration provided by the `SSH` module, as
well as the SSH wrapper scripts created via the `SshKnownHosts` module for the default server:

```terraform
module "ssh" {
  source      = "../Modules/SSH"
  serverNames = toset([module.server.serverName_g01])
}

module "ssh_wrapper" {
  source           = "../Modules/SshKnownHosts"
  moduleDir        = abspath(path.module)
  bin              = module.config.bin
  user             = module.config.loginUserName
  user_private_key = module.config.pk
  servers = {
    (module.server.serverName_g01) = {
      publicKey  = module.ssh.host_public_keys[module.server.serverName_g01]
      commonName = one(module.dns.common_names[hcloud_server.g01.ipv4_address])
    }
  }
}
```

The servers common name is fetched from the `DNS` module via its IP. 
The one function ensures that only one name has been registered to the IP:
To learn more about the applied function, visit:

- [HashiCorp - one](https://developer.hashicorp.com/terraform/language/functions/one)

### DNS

The template sets up the DNS provider with the required parameters:

```terraform
provider "dns" {
  update {
    server        = var.server
    key_name      = var.keyName
    key_algorithm = var.keyAlgorithm
    key_secret    = var.dns_secret
  }
}
```