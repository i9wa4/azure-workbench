# Development

Use `nix develop` and run the checks in the README. Stage new files before
running `nix flake check`.

If Nix is unavailable, use mise. If mise is missing,
[install it](https://mise.jdx.dev/getting-started.html) for the current user.
Review the flake, then run these commands from the repository root.

```sh
export MISE_EXPERIMENTAL=1
mise trust .
mise nix dev . -- terraform fmt -check -recursive
```

Use `mise nix dev . -- <command>` for other offline checks. The sandbox skips
the shell hook by default. If it cannot start, run `mise nix eval . --dev-shell`
and verify the full checks in GitHub Actions.
