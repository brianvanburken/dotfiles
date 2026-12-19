# Firefox enterprise policies as plain data, exposed as firefox.policies by ../firefox.nix
{
  lib,
  homeDirectory,
  extraExtensions,
}:

let
  # Extension ID to its slug on addons.mozilla.org
  extensions = {
    "uBlock0@raymondhill.net" = {
      slug = "ublock-origin";
      allowInPrivate = false;
    };
    "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
      slug = "vimium-ff";
      allowInPrivate = true;
    };
    "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}" = {
      slug = "auto-tab-discard";
      allowInPrivate = false;
    };
    # Fakes canvas and WebGL readouts, so sites still render but can't fingerprint them
    "CanvasBlocker@kkapsner.de" = {
      slug = "canvasblocker";
      allowInPrivate = true;
    };
  }
  // extraExtensions;
  forceInstallFromAddonsMozillaOrg =
    { slug, allowInPrivate }:
    {
      installation_mode = "force_installed";
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      # In the extensions panel, even when the extension asks for the toolbar
      default_area = "menupanel";
      private_browsing = allowInPrivate;
    };
  # Applied on every start; changes made in Firefox last until it restarts
  applyOnEveryStart = value: {
    Value = value;
    Status = "user";
  };

  toolbarLayout = {
    placements = {
      nav-bar = [
        "sidebar-button"
        "back-button"
        "forward-button"
        "stop-reload-button"
        "vertical-spacer"
        "urlbar-container"
        "unified-extensions-button"
        "downloads-button"
      ];
      TabsToolbar = [ ];
      vertical-tabs = [ "tabbrowser-tabs" ];
      PersonalToolbar = [ "personal-bookmarks" ];
      widget-overflow-fixed-list = [ ];
      # Firefox adds extension buttons here itself
      unified-extensions-area = [ ];
    };
    # Without it Firefox treats the layout as old and migrates it
    currentVersion = 28;
  };

  preferences = {
    # Look
    "extensions.activeThemeID" = "default-theme@mozilla.org";
    "browser.compactmode.show" = true;
    "browser.uidensity" = 1; # compact
    "browser.tabs.inTitlebar" = 1;
    "browser.toolbars.bookmarks.visibility" = "never";
    "browser.uiCustomization.state" = builtins.toJSON toolbarLayout;
    # Firefox's own context menu, without the Writing Tools and Services macOS adds
    "widget.macos.native-context-menus" = false;

    # Sidebar
    "sidebar.verticalTabs" = true;
    "sidebar.main.tools" = "bookmarks,passwords";

    # Address bar
    "browser.urlbar.suggest.engines" = false;
    "browser.urlbar.suggest.quickactions" = false;
    "browser.urlbar.suggest.topsites" = false;

    # Bookmarks
    "browser.bookmarks.defaultLocation" = "menu________";
    "browser.bookmarks.showMobileBookmarks" = false;

    # Network
    "network.prefetch-next" = false;
    "network.http.speculative-parallel-limit" = 0;
    "network.http.referer.disallowCrossSiteRelaxingDefault.top_navigation" = true;
    "media.av1.enabled" = false;

    # Developer tools
    "devtools.accessibility.enabled" = false;
    "devtools.application.enabled" = false;
    "devtools.memory.enabled" = false;
    "devtools.performance.enabled" = false;
    "devtools.styleeditor.enabled" = false;
    "devtools.netmonitor.persistlog" = true;

    # Backups
    "browser.backup.scheduled.enabled" = true;
    "browser.backup.location" = "${homeDirectory}/Documents/Restore Firefox";

    # Privacy
    "privacy.globalprivacycontrol.enabled" = true;
    "privacy.fingerprintingProtection" = true;
    "media.autoplay.default" = 5; # block audio and video
    "signon.firefoxRelay.feature" = "disabled";
    "signon.management.page.breach-alerts.enabled" = false;

    # Language
    "intl.accept_languages" = "en-us,en,nl";
    "intl.regional_prefs.use_os_locales" = true;
    "browser.translations.neverTranslateLanguages" = "nl,en";

    "browser.disableResetPrompt" = true;
  };
in
{
  ExtensionSettings = lib.mapAttrs (_: forceInstallFromAddonsMozillaOrg) extensions // {
    # Extensions installed by hand; managed ones need it in their own entry
    "*".default_area = "menupanel";
  };
  Preferences = lib.mapAttrs (_: applyOnEveryStart) preferences;

  DisableTelemetry = true;
  DisableFirefoxStudies = true;
  # Rollouts Mozilla pushes to change features remotely
  DisableRemoteImprovements = true;
  DisableFeedbackCommands = true;
  DisableProfileImport = true;
  DisableSetDesktopBackground = true;
  IPProtectionAvailable = false; # Firefox's own VPN; ProtonVPN covers it

  # Every AI feature off, except on-device translation
  AIControls = {
    Default = {
      Value = "blocked";
      Locked = true;
    };
    Translations.Value = "available";
  };
  VisualSearchEnabled = false;

  HttpsOnlyMode = "force_enabled";
  DNSOverHTTPS = {
    Enabled = true;
    ProviderURL = "https://dns.quad9.net/dns-query"; # blocks known-malicious domains
    Fallback = false;
    Locked = true;
  };
  NetworkPrediction = false;

  EnableTrackingProtection = {
    Value = true;
    Category = "strict";
    Cryptomining = true;
    EmailTracking = true;
    Fingerprinting = true;
    SuspectedFingerprinting = true;
    # No exceptions that loosen blocking to keep sites working
    BaselineExceptions = false;
    ConvenienceExceptions = false;
    Locked = true;
  };

  # No onboarding, tips or recommendations from Mozilla
  UserMessaging = {
    ExtensionRecommendations = false;
    FeatureRecommendations = false;
    FirefoxLabs = false;
    MoreFromMozilla = false;
    SkipOnboarding = true;
    UrlbarInterventions = false;
    WhatsNew = false;
    Locked = true;
  };
  # No Firefox Home: blank home page and new tab, and its content switched off
  Homepage = {
    URL = "about:blank";
    Locked = true;
  };
  NewTabPage = false;
  FirefoxHome = {
    Search = false;
    TopSites = false;
    SponsoredTopSites = false;
    Highlights = false;
    Stories = false;
    SponsoredStories = false;
    Weather = false;
    Widgets.Enabled = false;
    Locked = true;
  };
  FirefoxSuggest = {
    WebSuggestions = false;
    SponsoredSuggestions = false;
    ImproveSuggest = false;
    Locked = true;
  };
  SearchSuggestEnabled = false;
  OverrideFirstRunPage = "";
  OverridePostUpdatePage = "";
  # Proton Pass handles logins
  PasswordManagerEnabled = false;
  AutofillAddressEnabled = false;
  AutofillCreditCardEnabled = false;
  DisableFormHistory = true;
  DisableFirefoxAccounts = true;

  Permissions = {
    Notifications.BlockNewRequests = true;
    Location.BlockNewRequests = true;
    VirtualReality.BlockNewRequests = true;
  };

  # Locked, because older per-item settings in the profile would override unlocked defaults
  SanitizeOnShutdown = {
    Cache = true;
    Cookies = true;
    Downloads = true;
    FormData = true;
    History = true;
    OfflineApps = true;
    Sessions = true;
    SiteSettings = true;
    Locked = true;
  };

  # Same engine as terminal-browser
  SearchEngines = {
    Add = [
      {
        Name = "Ecosia";
        URLTemplate = "https://www.ecosia.org/search?q={searchTerms}";
      }
    ];
    Default = "Ecosia";
    PreventInstalls = true;
    Remove = [
      "Bing"
      "DuckDuckGo"
      "Google"
      "Perplexity"
      "Qwant"
      "Qwant Junior"
      "Reddit"
      "Startpage"
      "Wikipedia (en)"
      "YouTube"
      "eBay"
    ];
  };
}
