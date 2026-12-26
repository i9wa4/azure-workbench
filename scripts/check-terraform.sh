#!/usr/bin/env bash
set -euo pipefail

terraform fmt -check -diff -recursive
for root in bootstrap foundation databricks; do
  terraform -chdir="$root" init -backend=false -input=false -lockfile=readonly
  terraform -chdir="$root" validate
done
