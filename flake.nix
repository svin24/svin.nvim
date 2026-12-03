{
  description = "svin.nvim — personal Neovim config";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    accent-nvim = {
      url = "github:svin24/accent.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
      accent-nvim,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      homeModules.default = {
        imports = [ nixvim.homeModules.nixvim ];
        programs.nixvim = {
          enable = true;
          vimAlias = true;
          defaultEditor = true;
          # Host nixpkgs, not this flake's. Voyager's neovim is already cached;
          # this flake's nixpkgs rebuilds tree-sitter via a cargo/gcc bootstrap.
          nixpkgs.useGlobalPackages = true;
          imports = [
            accent-nvim.nixvimModules.default
            ./nix/config.nix
          ];
        };
      };
      homeManagerModules.default = self.homeModules.default;

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = nixvim.legacyPackages.${system}.makeNixvimWithModule {
            inherit pkgs;
            module = {
              imports = [
                accent-nvim.nixvimModules.default
                ./nix/config.nix
              ];
            };
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
