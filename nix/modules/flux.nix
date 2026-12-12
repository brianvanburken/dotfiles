{ isDarwin, lib, ... }:

lib.optionalAttrs isDarwin { homebrew.casks = [ "flux-app" ]; }
