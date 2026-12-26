# Development

Use `nix develop` and run the checks in the README. Stage new files before
running `nix flake check`. Keep the Terraform version in `.terraform-version`.

If Nix is unavailable, [install mise](https://mise.jdx.dev/getting-started.html)
for the current user if needed. Review the flake, then run these commands from
the repository root in the same shell.

```sh
export MISE_EXPERIMENTAL=1 TENV_AUTO_INSTALL=true
mise trust .
tenv_dir=$(mise nix build --no-build .#tenv)
azure_dir=$(mise nix build --no-build .#azure-cli)
export PATH="$tenv_dir/bin:$azure_dir/bin:$PATH"
terraform version
az version
```

This uses the signed Nix cache and skips shell hooks. For individual checks,
use the exported Nix packages.

```sh
nixfmt=$(mise nix build --no-build .#nixfmt)
"$nixfmt/bin/nixfmt" --check flake.nix
```

Run `bash scripts/check-terraform.sh` for Terraform changes. If the runner
blocks provider sockets, verify all three roots in GitHub Actions. Confirm
CI also passes the full pre-commit suite.
