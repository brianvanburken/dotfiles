{
  # The key itself is generated per machine by setup/install-macos.sh or setup/install-nixos.sh.
  # No package: UseKeychain (nix/darwin/home) only works with macOS's own ssh.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*".AddKeysToAgent = "yes";
  };
}
