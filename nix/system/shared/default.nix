{ user, ... }:

{
  imports = [ ./nixpkgs.nix ];

  # The platform modules set users.users.<name>.home, which Home Manager reads
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-nix";
    users.${user.name} = import ./home.nix;
  };
}
