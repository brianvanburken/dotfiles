{
  description = "macOS and NixOS dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    # For packages that must track their latest release, like the coding agents
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Plasma settings for Home Manager; only trunk supports Plasma 6
    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";
    # Pins Homebrew and its taps, so casks and formulae only change with flake.lock
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-homebrew.inputs.brew-src.follows = "brew-src";
    # Locked together with homebrew-core, which needs a Homebrew at least as new as itself
    brew-src = {
      url = "github:Homebrew/brew";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    rust-skills = {
      url = "github:leonardomso/rust-skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      # Each directory in nix/machines is one machine, named after its hostname: <os>-<form>-<purpose>
      machineNames = lib.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./nix/machines)
      );
      machineNamesStartingWith = prefix: lib.filter (lib.hasPrefix prefix) machineNames;

      mkMac =
        hostName:
        nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit inputs;
            # For modules that set macOS- or NixOS-only options; pkgs can't decide which options exist
            isDarwin = true;
            user.name = "brianvanburken";
          };
          modules = [
            ./nix/machines/${hostName}
            { networking.hostName = hostName; }
          ];
        };

      darwinConfigurations = lib.genAttrs (machineNamesStartingWith "macos-") mkMac;

      mkNixos =
        hostName:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            isDarwin = false;
            # NixOS doesn't allow dots in user names
            user.name = "brianvanburken";
          };
          modules = [
            ./nix/machines/${hostName}
            { networking.hostName = hostName; }
          ];
        };

      nixosConfigurations = lib.genAttrs (machineNamesStartingWith "nixos-") mkNixos;

      # `nix flake check` builds every machine of the platform it runs on
      checks = lib.foldl' lib.recursiveUpdate { } (
        lib.mapAttrsToList (name: machine: {
          ${machine.pkgs.stdenv.hostPlatform.system}.${name} = machine.config.system.build.toplevel;
        }) (darwinConfigurations // nixosConfigurations)
      );

      forEachSystem =
        mkOutput:
        lib.genAttrs [ "aarch64-darwin" "aarch64-linux" ] (
          system: mkOutput nixpkgs.legacyPackages.${system}
        );
    in
    {
      inherit darwinConfigurations nixosConfigurations checks;
      formatter = forEachSystem (pkgs: pkgs.nixfmt-tree);
      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            fish-lsp
            lua-language-server
          ];
        };
      });
    };
}
