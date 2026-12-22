{
  asPrimaryUser,
  config,
  isDarwin,
  lib,
  options,
  user,
  ...
}:

let
  homeDirectory = config.users.users.${user.name}.home;
  pluginPreferencesDirectory = "${homeDirectory}/Library/Application Support/com.colliderli.iina/plugins/.preferences";
  ytdlPluginPreferences = lib.escapeShellArg "${pluginPreferencesDirectory}/io.iina.ytdl.plist";
  # A path that survives yt-dlp updates, since a running IINA writes its own copy of the settings back
  ytdlp = "/etc/profiles/per-user/${user.name}/bin/yt-dlp";
  # The config's YouTube args minus formats=dashy, whose byte-range fragments the plugin can't play.
  # Replaces the config's whole youtube entry, so keep in sync with yt-dlp.nix.
  # The config's request sleeps protect bulk downloads but delay playback by seconds.
  ytdlRawOptions = "--extractor-args youtube:player-client=default,-tv_simply;player_js_variant=tv --sleep-requests 0";
in
lib.optionalAttrs isDarwin (
  lib.mkMerge [
    {
      homebrew.casks = [ "iina" ];

      # IINA has no preferences for these, so pass them to mpv directly
      system.defaults.CustomUserPreferences."com.colliderli.iina" = {
        enableAdvancedSettings = true;
        userOptions = [
          [
            "sub-scale"
            "0.5"
          ]
          # YouTube throttles open-ended HTTP requests below playback speed, but not ranged ones.
          # IINA can't open a file smaller than the range, which silenced short videos' audio.
          # YouTube answers 403 until a few seconds after extraction (yt-dlp's available_at),
          # which the Online Media plugin ignores, so retry 403s with backoff (0, 1, 3, 7 s).
          [
            "stream-lavf-o"
            "request_size=1048576,reconnect=1,reconnect_on_http_error=403,reconnect_delay_max=7"
          ]
        ];
      };

      # The Online Media plugin plays URLs, by default with a yt-dlp it downloads itself.
      # Ours has deno built in (leave the plugin's JS runtime empty: it passes a bare path, which yt-dlp rejects)
      # and reads ~/.config/yt-dlp/config. Merged into the plist, so other plugin settings stay.
      # Quit IINA before switching after a change here, or it overwrites the change with its in-memory settings.
      # Needs Full Disk Access for IINA (manual): without it macOS blocks the Firefox cookies,
      # and YouTube answers many videos with a bot check.
      system.activationScripts.postActivation.text = ''
        ${asPrimaryUser} mkdir -p ${lib.escapeShellArg pluginPreferencesDirectory}
        ${asPrimaryUser} defaults write ${ytdlPluginPreferences} ytdl_path -string ${lib.escapeShellArg ytdlp}
        ${asPrimaryUser} defaults write ${ytdlPluginPreferences} raw_options -string ${lib.escapeShellArg ytdlRawOptions}
        ${asPrimaryUser} defaults write ${ytdlPluginPreferences} video_quality -string use_max
        ${asPrimaryUser} defaults write ${ytdlPluginPreferences} max_video_height -int 1080
      '';
    }
    # Only on machines with ./firefox.nix
    (lib.optionalAttrs (options ? firefox) {
      firefox.extraExtensions."open_in_iina_firefox@iina.io" = {
        slug = "open-in-iina-x";
        allowInPrivate = false;
      };
    })
  ]
)
