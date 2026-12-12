{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin { homebrew.casks = [ "synology-drive" ]; }
