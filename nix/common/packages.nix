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
    ffmpeg
    gh
    git
    gitleaks
    jq
    ripgrep
    yt-dlp
    zoxide
  ];
}
