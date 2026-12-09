{ config, ... }:

{
  programs.firefox = {
    enable = true;
    inherit (config.firefox) policies;
  };
}
