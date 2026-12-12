# Dotfiles

## Install

On a freshly wiped Mac (Apple Silicon):

`zsh -c "$(curl -fsSL https://raw.githubusercontent.com/brianvanburken/dotfiles/main/setup/install-macos.sh)"`

On a fresh NixOS install, logged in as the user from `flake.nix`:

`bash -c "$(curl -fsSL https://raw.githubusercontent.com/brianvanburken/dotfiles/main/setup/install-nixos.sh)"`

## Apply changes

From the repository root, on macOS:

`sudo darwin-rebuild switch --flake .`

On NixOS:

`sudo nixos-rebuild switch --flake .`

## Layout

- `nix/machines/<os>-<form>-<purpose>/`: one machine, named after its hostname. `macos-` machines build with nix-darwin, `nixos-` machines with NixOS. Each imports its base, then the profiles and modules it wants.
- `nix/darwin`, `nix/nixos`, `nix/shared`: the base every Mac, every NixOS machine, or both get: Nix, the user, Home Manager, and on Macs Homebrew and macOS settings.
- `nix/modules`: one app or tool per file, with its packages and Home Manager config together, like `git.nix`. A module works on both systems where the app exists; Mac-only apps do nothing on NixOS. Config that stays a file, like Lua or fish, sits next to its module in a directory of the same name.
- `nix/profiles`: named lists of modules, like `developer.nix` or `personal.nix`.
- `nix/packages`: packages that nixpkgs lacks.
