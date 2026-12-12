function nix-chrome --description "Run Google Chrome from nixpkgs with a throwaway profile"
    set -l profile_directory (mktemp -d); or return 1

    NIXPKGS_ALLOW_UNFREE=1 nix run --impure nixpkgs#google-chrome -- \
        --user-data-dir=$profile_directory \
        --use-mock-keychain \
        --no-first-run \
        --no-default-browser-check \
        --disable-search-engine-choice-screen \
        --metrics-recording-only \
        --disable-breakpad \
        --disable-domain-reliability \
        --disable-background-networking \
        $argv

    rm -rf $profile_directory
end
