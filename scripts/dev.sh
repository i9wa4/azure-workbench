#!/usr/bin/env bash
set -euo pipefail

if (($# == 0)); then set -- bash; fi

if command -v nix >/dev/null; then
  exec nix develop --command "$@"
fi

# A restricted Linux runner may support Nix cache downloads but not Bubblewrap.
export MISE_EXPERIMENTAL=1
azure=$(mise nix build --no-build .#azure-cli)
export PATH="$azure/bin:$PATH"

# Terraform is absent from the signed cache. Resolve its version from the flake.
out=$(mise nix eval .#terraform)
version=${out##*-terraform-}
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Unexpected Terraform output: $out" >&2
  exit 1
fi
exec mise exec "terraform@$version" -- "$@"
