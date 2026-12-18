{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin { homebrew.casks = [ "slack" ]; }
