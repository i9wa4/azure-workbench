{
  description = "Azure Workbench";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }: {
    devShells = nixpkgs.lib.genAttrs
      [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ]
      (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = p: nixpkgs.lib.getName p == "terraform";
          };
        in {
          default = pkgs.mkShellNoCC {
            packages = [ pkgs.terraform pkgs.azure-cli ];
          };
        });
  };
}
