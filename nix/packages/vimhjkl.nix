# Vim trainer; upstream only ships a Homebrew formula
{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication rec {
  pname = "vimhjkl";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "S-Sigdel";
    repo = "vimhjkl";
    tag = "v${version}";
    hash = "sha256-uBXz2O2PwtnmibaR4e/l+lKIUh7WN2Hvh6nUfpUuEeA=";
  };

  # Upstream pins uv_build below the version nixpkgs ships
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"uv_build>=0.11,<0.12"' '"uv_build"'
  '';

  build-system = [ python3Packages.uv-build ];

  pythonImportsCheck = [ "vimhjkl" ];

  meta = {
    description = "Terminal trainer that drills advanced Vim techniques in real vim/nvim";
    homepage = "https://github.com/S-Sigdel/vimhjkl";
    license = lib.licenses.mit;
    mainProgram = "vimhjkl";
  };
}
