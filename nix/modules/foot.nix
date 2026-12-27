{ user, ... }:

{
  home-manager.users.${user.name}.programs.foot = {
    enable = true;
    settings = {
      main.font = "monospace:size=13";
      mouse.hide-when-typing = "yes";

      # Ayu Dark
      colors-dark = {
        background = "0A0E14";
        foreground = "B3B1AD";
        regular0 = "01060E";
        regular1 = "EA6C73";
        regular2 = "91B362";
        regular3 = "F9AF4F";
        regular4 = "53BDFA";
        regular5 = "FAE994";
        regular6 = "90E1C6";
        regular7 = "C7C7C7";
        bright0 = "686868";
        bright1 = "F07178";
        bright2 = "C2D94C";
        bright3 = "FFB454";
        bright4 = "59C2FF";
        bright5 = "FFEE99";
        bright6 = "95E6CB";
        bright7 = "FFFFFF";
      };
    };
  };
}
