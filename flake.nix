{
  description = "svin.nvim — personal Neovim config";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    accent-nvim = {
      url = "github:svin24/accent.nvim";
      flake = false;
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
      # accent.nvim colorscheme, built from the flake input.
      accentModule =
        { pkgs, ... }:
        {
          extraPlugins = [
            (pkgs.vimUtils.buildVimPlugin {
              pname = "accent.nvim";
              version = accent-nvim.shortRev or "dirty";
              src = accent-nvim;
            })
          ];
        };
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
          imports = [
            accentModule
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
                accentModule
                ./nix/config.nix
              ];
            };
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
