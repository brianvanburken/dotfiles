{
  lib,
  pkgs,
  ...
}:

let
  # rust-analyzer is left out so the one from the project flake, which matches its toolchain, is used
  languageServers = with pkgs; [
    elmPackages.elm-language-server
    fish-lsp
    lua-language-server
    markdown-oxide
    oxfmt
    oxlint
    taplo
    copilot-language-server
    typescript
    vscode-langservers-extracted
    yaml-language-server
  ];

  # Suffixed so tools from a project's PATH (node_modules, flakes) win.
  # Binary wrapper instead of wrapNeovim's bash script saves ~10ms per launch.
  neovim = pkgs.symlinkJoin {
    name = "neovim-${pkgs.neovim-unwrapped.version}";
    paths = [ pkgs.neovim-unwrapped ];
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    postBuild = ''
      wrapProgram $out/bin/nvim --suffix PATH : ${lib.makeBinPath languageServers}
    '';
  };

  # From unstable so grammars stay close to upstream; queries ship with them
  treesitterGrammars = pkgs.symlinkJoin {
    name = "treesitter-grammars";
    paths =
      (pkgs.unstable.vimPlugins.nvim-treesitter.withPlugins (
        grammars: with grammars; [
          bash
          css
          csv
          diff
          dtd
          elixir
          elm
          fish
          git_config
          git_rebase
          gitcommit
          gitignore
          graphql
          haskell
          html
          htmldjango
          ini
          javascript
          json
          nix
          python
          ruby
          rust
          scss
          toml
          tsv
          typescript
          xml
          yaml
        ]
      )).dependencies;
  };

  plugins = with pkgs.vimPlugins; {
    "fff" = fff-nvim;
    "flash.nvim" = flash-nvim;
    "lsp-progress.nvim" = lsp-progress-nvim;
    "nvim-surround" = nvim-surround;
    "nvim-treesitter" = pkgs.unstable.vimPlugins.nvim-treesitter;
    "vim-startuptime" = vim-startuptime;
  };
in
{
  home.packages = [ neovim ];

  xdg.dataFile =
    lib.mapAttrs' (
      name: plugin: lib.nameValuePair "nvim/site/pack/nix/opt/${name}" { source = plugin; }
    ) plugins
    // {
      # In start/ so parsers and queries are on the runtimepath without packadd
      "nvim/site/pack/nix/start/treesitter-grammars".source = treesitterGrammars;
    };
}
