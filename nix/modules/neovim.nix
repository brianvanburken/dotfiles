{
  lib,
  pkgs,
  user,
  ...
}:

let
  # Only global servers; project servers come from each project's devShell via direnv
  languageServers = with pkgs; [
    copilot-language-server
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

  # Queries nest their inherited queries (javascript -> ecma, jsx) as dependencies
  withDependencies =
    plugin: [ plugin ] ++ lib.concatMap withDependencies (plugin.dependencies or [ ]);

  # Queries ship with the grammars
  treesitterGrammars = pkgs.symlinkJoin {
    name = "treesitter-grammars";
    paths = lib.unique (
      lib.concatMap withDependencies
        (pkgs.vimPlugins.nvim-treesitter.withPlugins (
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
            kotlin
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
        )).dependencies
    );
  };

  plugins = with pkgs.vimPlugins; {
    "fff" = fff-nvim;
    "flash.nvim" = flash-nvim;
    "lsp-progress.nvim" = lsp-progress-nvim;
    "nvim-surround" = nvim-surround;
    "nvim-treesitter" = pkgs.vimPlugins.nvim-treesitter;
    "vim-startuptime" = vim-startuptime;
  };
in
{
  allowedUnfreePackageNames = [ "copilot-language-server" ];

  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  home-manager.users.${user.name} =
    { config, ... }:
    let
      # vim.loader only recompiles a Lua file when its mtime or size changes. Store files all
      # have the same mtime, so an update that keeps the size would run the old bytecode.
      clearLuaCache = ''rm -rf "${config.xdg.cacheHome}/nvim/luac"'';
    in
    {
      home.packages = [ neovim ];

      xdg.configFile.nvim = {
        source = ./neovim;
        recursive = true;
        onChange = clearLuaCache;
      };

      xdg.dataFile =
        lib.mapAttrs' (
          name: plugin:
          lib.nameValuePair "nvim/site/pack/nix/opt/${name}" {
            source = plugin;
            onChange = clearLuaCache;
          }
        ) plugins
        // {
          # In start/ so parsers and queries are on the runtimepath without packadd
          "nvim/site/pack/nix/start/treesitter-grammars".source = treesitterGrammars;
        };
    };
}
