# Repository development instructions

Use `nix develop`. Follow the [development checks](README.md#1-development).
Stage new files before running `nix flake check`. The nix-overlay input in
`flake.lock` pins Terraform.

If Nix is unavailable, [install mise](https://mise.jdx.dev/getting-started.html)
for the current user if needed. Review the flake and run the following from
the repository root in Bash. Run it again after a lockfile change.

```sh
set -e
export MISE_EXPERIMENTAL=1 TENV_AUTO_INSTALL=true
mise trust .
tenv_dir=$(mise nix build --no-build .#tenv)
azure_dir=$(mise nix build --no-build .#azure-cli)
export PATH="$tenv_dir/bin:$azure_dir/bin:$PATH"
out=$(mise nix eval .#terraform)
version=${out##*-terraform-}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
export TFENV_TERRAFORM_VERSION="$version"
terraform version
az version
```

This uses the signed Nix cache for tenv and Azure CLI. tenv installs the
official Terraform release. Shell hooks are skipped. For individual checks,
use the exported Nix packages.

```sh
nixfmt=$(mise nix build --no-build .#nixfmt)
"$nixfmt/bin/nixfmt" --check flake.nix
```

Run `bash scripts/check-terraform.sh` for Terraform changes. If the runner
blocks provider sockets, verify all three roots in GitHub Actions. Confirm
CI also passes the full pre-commit suite.
