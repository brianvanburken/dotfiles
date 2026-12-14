{ pkgs, ... }:

{
  # LLMs prefer to script in Python. On macOS this also shadows the /usr/bin/python3 stub,
  # which pops up the command line tools installer.
  environment.systemPackages = [ pkgs.python3 ];
}
