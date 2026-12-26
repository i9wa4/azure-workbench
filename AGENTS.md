# Development

Use `nix develop` and run the checks in the README. Stage new files before
running `nix flake check`.

If Nix is unavailable, [install mise](https://mise.jdx.dev/getting-started.html)
for the current user if needed. Review the flake, then run from the repo root.

```sh
mise trust .
bash scripts/dev.sh terraform fmt -check -recursive
bash scripts/dev.sh az version
```

Run `bash scripts/dev.sh` for a shell. The mise fallback gets Azure CLI from
the signed Nix cache and installs the Terraform version selected by the flake.
It skips shell hooks. For individual checks, use the exported Nix packages.

```sh
export MISE_EXPERIMENTAL=1
nixfmt=$(mise nix build --no-build .#nixfmt)
"$nixfmt/bin/nixfmt" --check flake.nix
```

Run `bash scripts/dev.sh bash scripts/check-terraform.sh` for Terraform changes.
If the runner blocks provider sockets, verify all three roots in GitHub Actions.
Confirm CI also passes the full pre-commit suite.
