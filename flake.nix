{
  description = "svin.nvim — personal Neovim config";

  inputs = {
    # 0.1 is unstable (27.05), same release as the NixOS hosts. Nixvim main
    # tracks that release; nixos-26.05 does not.
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
          # Same 27.05 pkgs as the host, so the release check stays quiet and
          # Voyager reuses its cached neovim instead of a second nixpkgs.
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
