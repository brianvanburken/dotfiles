{ user, ... }:

{
  # Also installs yt-dlp; this module has no way to leave the package out
  home-manager.users.${user.name}.programs.yt-dlp = {
    enable = true;
    # Values are written as-is after the option, so ones with spaces carry their own quotes
    settings = {
      abort-on-unavailable-fragment = true;
      add-metadata = true;
      concurrent-fragments = 8;
      cookies-from-browser = "firefox";
      embed-subs = true;
      embed-thumbnail = true;
      extractor-args = ''"youtube:player-client=default,-tv_simply;player_js_variant=tv;formats=dashy"'';
      format = ''"bv*+ba/b"'';
      format-sort = "res:1440,vcodec:vp9";
      ignore-errors = true;
      no-playlist = true;
      output = ''"%(channel)s/%(title).100B [%(id).50B].%(ext)s"'';
      path = "~/Downloads/Videos/";
      restrict-filenames = true;
      retry-sleep = [
        "exp=1:30"
        "fragment:exp=1:30"
      ];
      sleep-requests = "0.75";
      sleep-subtitles = 5;
      sub-langs = ''"en,en-orig,en-US,en-GB"'';
      throttled-rate = "100K";
      trim-filenames = 200;
      write-auto-subs = true;
      write-subs = true;
    };
  };
}
