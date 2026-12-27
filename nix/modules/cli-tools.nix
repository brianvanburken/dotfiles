{ pkgs, ... }:

{
  # Command-line tools that need no configuration
  environment.systemPackages = with pkgs; [
    fd
    gh
    jq
    nh
  ];
}
