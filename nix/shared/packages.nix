{ pkgs, ... }:

{
  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  environment.systemPackages = with pkgs; [
    delta
    eza
    fd
    gh
    git
    gitleaks
    jq
    ripgrep
    zoxide
  ];
}
