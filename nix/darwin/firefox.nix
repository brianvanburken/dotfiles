{ config, ... }:

{
  # Enterprise policies for the Homebrew Firefox; check them in about:policies.
  # Activation runs as root, so a bare domain would land in /var/root instead.
  system.defaults.CustomSystemPreferences."/Library/Preferences/org.mozilla.firefox" =
    config.firefox.policies
    // {
      EnterprisePoliciesEnabled = true;
    };
}
