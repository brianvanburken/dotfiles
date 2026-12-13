{ isDarwin, ... }:

if isDarwin then
  # The standalone app, which Tailscale recommends over the App Store one
  { homebrew.casks = [ "tailscale-app" ]; }
else
  { services.tailscale.enable = true; }
