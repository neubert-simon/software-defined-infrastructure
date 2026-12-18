# Troubleshooting

This section chronicles common issues encountered while working on the submissions that are too general to explain every
time in any given solution.

## Server Type

Every exercise solution that requires server creation uses the cheapest Hetzner server type `cx23`.
These servers are not selectable via the GUI, but can still be created via the API.
It can happen that all servers of this type are unavailable, in which case `terrraform apply` will produce the error:

> resource unavailable

If this were to happen, you may elect to switch to a more expensive server type like `cx02` to continue verifying the
submitted solutions.

## File Permissions

If shell scripts aren't executable after cloning the repository, check and set the execution permissions for your user.
When writing files to directories (like e.g. `/usr/bin`), ensure these directories can be written to.