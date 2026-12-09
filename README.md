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

- `nix/machines/<os>-<form>-<purpose>/`: one machine, named after its hostname. `macos-` machines build with nix-darwin, `nixos-` machines with NixOS.
- `nix/shared`, `nix/darwin`, `nix/nixos`: modules for every machine, every Mac and every NixOS machine. Each machine imports its own profiles from these, like `personal.nix` or `plasma.nix`.
- `nix/home`, `nix/darwin/home`: Home Manager for every machine and for Macs only. One module per app, like `git.nix`. Config that stays a file, like Lua or fish, sits next to its module in a directory of the same name.
