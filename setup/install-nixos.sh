#!/usr/bin/env bash

set -e
set -o pipefail

# Location where to store code
readonly DEV_DIR="${HOME}/Developer"

# Location where to store configurations. Fixed, because nix/system/shared/home.nix
# links app-written configs to this checkout.
readonly DOT_DIR="${DEV_DIR}/personal/dotfiles"

# Name of dotfiles repo
readonly DOT_REPO="brianvanburken/dotfiles"

# A fresh NixOS has flakes disabled until the first rebuild
export NIX_CONFIG="experimental-features = nix-command flakes"

# ANSI color codes
readonly LIGHT_GREEN='\033[1;32m'
readonly WHITE='\033[1;37m'
readonly LIGHT_CYAN='\033[1;36m'
readonly YELLOW='\033[1;33m'
readonly LIGHT_RED='\033[1;31m'
readonly NO_COLOR='\033[0m'

action() {
    echo -e "${WHITE}--->${NO_COLOR} $1"
}

ok() {
    echo -e "${LIGHT_GREEN}[OK]${NO_COLOR} $1"
}

input() {
    echo -e "${WHITE}[INPUT]${NO_COLOR} $1"
}

notice() {
    echo -e "${LIGHT_CYAN}[NOTICE]${NO_COLOR} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NO_COLOR} $1"
}

error() {
    echo -e "${LIGHT_RED}[ERROR]${NO_COLOR} $1"
}

cached_sudo() {
    if ! sudo -n true &> /dev/null; then
        input "We will need admin permissions for the next steps. Please enter your password and press <ENTER>"
    fi
    sudo -v
    if (( $# > 0 )); then
        sudo "${@}"
    fi
}

drop_sudo_credentials() {
    sudo -K
}

# Make sure we always cleanup whenever this script exits, no matter how it exits
trap drop_sudo_credentials EXIT

action "Setting up NixOS"

if [[ ! -f /etc/NIXOS ]]; then
    error "This setup only supports NixOS."
    exit 1
fi

if (( EUID == 0 )); then
    error "Run this script as your own user, not as root."
    exit 1
fi

# Get sudo credentials
cached_sudo

if ! lsblk --noheadings --output TYPE | grep -qx crypt; then
    warning "No encrypted disk found. NixOS can only set up disk encryption while installing."
else
    ok "Disk is encrypted"
fi

action "Creating special directories"
mkdir -p "${DEV_DIR}/personal"
mkdir -p "${DEV_DIR}/oss"
mkdir -p "${DEV_DIR}/work"

# A fresh NixOS has no git until the first rebuild
if ! command -v git &> /dev/null; then
    action "Fetching git"
    PATH="$(nix build --no-link --print-out-paths 'nixpkgs#git^out')/bin:${PATH}"
fi

if [ ! -d "$DOT_DIR" ]; then
    action "Cloning configurations"
    git clone "https://github.com/${DOT_REPO}.git" "$DOT_DIR"
    ok "Created configurations directory at ${DOT_DIR}"
else
    ok "Dotfiles already present"
fi

# Each nix/machines/nixos-* directory is a machine named after the hostname it sets
machine_names=()
for machine_dir in "${DOT_DIR}"/nix/machines/nixos-*/; do
    [[ -d "$machine_dir" ]] && machine_names+=("$(basename "$machine_dir")")
done
if (( ${#machine_names[@]} == 0 )); then
    error "No machines found. Create ${DOT_DIR}/nix/machines/nixos-<form>-<purpose>/default.nix, git add it and re-run this script."
    exit 1
fi
input "Pick the machine to install"
PS3="> "
select machine_hostname in "${machine_names[@]}"; do
    [[ -n "$machine_hostname" ]] && break
done
if [[ -z "$machine_hostname" ]]; then
    error "No machine picked."
    exit 1
fi
readonly machine_hostname
ok "Using the ${machine_hostname} machine"

# Disk UUIDs change with every install, so it always describes this machine
action "Writing the hardware configuration"
hardware_config="${DOT_DIR}/nix/machines/${machine_hostname}/hardware-configuration.nix"
cached_sudo
sudo nixos-generate-config --show-hardware-config > "$hardware_config"
# Flakes only see files that git tracks
git -C "$DOT_DIR" add "$hardware_config"
ok "Wrote ${hardware_config}, commit it when it changed"

# The machine sets no password, so only a user created by the installer can log in
machine_has_user="$(nix eval "${DOT_DIR}#nixosConfigurations.${machine_hostname}.config.users.users" --apply "users: users ? \"$(whoami)\"")"
if [[ "$machine_has_user" != "true" ]]; then
    error "The ${machine_hostname} machine has no user $(whoami). Reinstall NixOS with the user name from flake.nix."
    exit 1
fi

action "Setting secure permissions for ssh directory"
mkdir -p "${HOME}/.ssh"
find "${HOME}/.ssh" -type d -exec chmod 700 {} +
find "${HOME}/.ssh" -type f -exec chmod 600 {} +
ok "Permissions for ssh directory are secure"

readonly ssh_key="${HOME}/.ssh/id_ed25519"
if [[ ! -f "$ssh_key" ]]; then
    action "Generating an SSH key for this machine"
    input "Choose a passphrase for the key"
    ssh-keygen -t ed25519 -C "$machine_hostname" -f "$ssh_key"
    ok "Generated ${ssh_key}"
else
    ok "SSH key found."
fi

# Boot instead of switch: switching can end the desktop session this script runs in
action "Building the NixOS configuration"
cached_sudo nixos-rebuild boot --flake "${DOT_DIR}#${machine_hostname}"
# Appended, so sudo stays the setuid wrapper from /run/wrappers/bin
export PATH="${PATH}:/nix/var/nix/profiles/system/sw/bin"
ok "System and dotfiles are configured for the next boot"

action "Logging in to GitHub"
readonly github_key_scopes="admin:public_key,admin:ssh_signing_key"
if ! gh auth status --hostname github.com &> /dev/null; then
    gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web --scopes "$github_key_scopes"
fi
# Listing needs the key scopes, which an existing login may lack
if ! gh api user/keys --silent &> /dev/null || ! gh api user/ssh_signing_keys --silent &> /dev/null; then
    gh auth refresh --hostname github.com --scopes "$github_key_scopes"
fi

# Also for an existing key: a run that generated it may have stopped before this step
action "Registering the SSH key with GitHub"
ssh_public_key="$(cut -d ' ' -f 1,2 "${ssh_key}.pub")"
for key_type in authentication signing; do
    if [[ "$key_type" == "authentication" ]]; then
        endpoint="user/keys"
    else
        endpoint="user/ssh_signing_keys"
    fi
    if gh api "$endpoint" --paginate --jq '.[].key' | grep -qxF "$ssh_public_key"; then
        ok "SSH key is registered on GitHub for ${key_type}"
    else
        gh ssh-key add "${ssh_key}.pub" --title "$machine_hostname" --type "$key_type"
        ok "Registered the SSH key on GitHub for ${key_type}"
    fi
done

# Kept out of the repo. Lists every machine's signing key so their commits verify.
action "Writing allowed signers from GitHub"
git_email="$(nix eval --raw "${DOT_DIR}#nixosConfigurations.${machine_hostname}.config.home-manager.users" --apply "users: users.\"$(whoami)\".programs.git.settings.user.email")"
gh api user/ssh_signing_keys --paginate --jq '.[] | "\(.title)\t\(.key)"' |
    while IFS=$'\t' read -r key_title key; do
        printf '# %s\n%s %s\n' "$key_title" "$git_email" "$key"
    done > "${HOME}/.ssh/allowed_signers.tmp"
# Only replace the old file once the full list arrived
mv "${HOME}/.ssh/allowed_signers.tmp" "${HOME}/.ssh/allowed_signers"
ok "Wrote ~/.ssh/allowed_signers"

# Switch to SSH last, once GitHub knows this machine's key
action "Switching dotfiles remote to SSH"
git -C "$DOT_DIR" remote set-url origin "git@github.com:${DOT_REPO}.git"

ok "Your NixOS machine is configured!"
notice "Reboot to start the new configuration."
# Only ssh-agent starts empty; GNOME Keyring's agent loads the key itself
starts_ssh_agent="$(nix eval "${DOT_DIR}#nixosConfigurations.${machine_hostname}.config.programs.ssh.startAgent")"
if [[ "$starts_ssh_agent" == "true" ]]; then
    # Git signs with the agent's first key
    notice "After each boot, run ssh-add once so git can sign commits."
fi

exit 0
