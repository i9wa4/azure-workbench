# azure-workbench

Terraform configuration for a personal Azure Databricks workspace.

Each Terraform root owns a separate state. Apply them in order.

1. `bootstrap` creates the storage account and private container. Back up its
   local state securely.
2. `foundation` creates a resource group in Japan East (`foundation.tfstate`).
3. `databricks` creates a Premium workspace without a persistent cluster
   (`databricks.tfstate`).

The workspace looks up the resource group by name. Serverless availability
depends on the account and region. Check pricing and networking costs first.

## 1. Development

Run `nix develop` to install pre-commit hooks. The
[nix-overlay](https://github.com/i9wa4/nix-overlay) input pins Terraform.
Dependabot checks flake inputs monthly. To pick up a merged release immediately,
run `nix flake update nix-overlay` and review the lockfile diff. Intel Macs use
tenv with the same Terraform version.

Stage new files before running Nix checks. Review and stage formatter changes.

- `nix fmt` formats Nix, shell and Markdown files.
- `nix flake check` runs formatting checks and the offline pre-commit suite.
- `bash scripts/check-terraform.sh` checks formatting and validates all three
  roots without accessing Azure. The hook runs it on Terraform changes.
  Provider installation requires network access.
- After changing workflow dependencies, run `nix run '.#gh-actions-lock'`
  and commit the updated lockfile.

## 2. Bootstrap once

Enter the Nix shell on macOS or Linux. Select a dedicated subscription where you
can create resource groups and storage, then choose a globally unique storage
account name (3–24 lowercase letters and digits).

```sh
nix develop
az login
az account set --subscription '<subscription-id>'
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
export TF_VAR_storage_account_name='<storage-account-name>'
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
```

Keep the same storage account name for future runs. Back up
bootstrap/terraform.tfstate in encrypted storage. Keep state, plans and
credentials out of Git.

## 3. Deploy through GitHub Actions

1. Restrict the `azure` environment to the `main` branch and disable
   administrator bypass.

2. Configure an Entra federated identity for GitHub Actions with issuer
   `https://token.actions.githubusercontent.com`, audience
   `api://AzureADTokenExchange` and the following immutable subject for this
   repository. Confirm the owner and repository IDs before deploying from a
   fork or after a transfer.

   ```text
   repo:i9wa4@127664533/azure-workbench@1512186507:environment:azure
   ```

3. Grant it Storage Blob Data Contributor on the state container and permissions
   to create the resource group and Databricks workspace in the selected
   subscription. Ensure the required Azure resource providers are registered.

4. Set environment secrets `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`,
   `AZURE_SUBSCRIPTION_ID` and `STATE_ACCOUNT` (the storage account name).

5. Run **Actions → ci → Run workflow** on main for foundation.
   Inspect the plan, then run again with **Apply changes** selected.
   This creates and applies a fresh plan. Repeat for databricks.

PRs and pushes run checks only. Workflow logs are public. Keep sensitive values
out of resource names and outputs.
