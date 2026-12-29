{
  lib,
  stdenvNoCC,
  themex,
}:

# themeX generates every target in one run. The plasma and obsidian packages
# take their files from this one.
let
  # theme.yml is the only place the version is written. Nix cannot parse YAML,
  # so take the line itself.
  versionLine = lib.findFirst (lib.hasPrefix "version: ") (throw "no version in theme.yml") (
    lib.splitString "\n" (builtins.readFile ../pro-colors.themeX/theme.yml)
  );
in
stdenvNoCC.mkDerivation {
  pname = "kary-pro-colors";
  version = lib.removePrefix "version: " versionLine;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../pro-colors.themeX/theme.yml
    ];
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ themex ];

  buildPhase = ''
    runHook preBuild
    themex pro-colors.themeX
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r builds $out/share/kary-pro-colors

    runHook postInstall
  '';

  meta = {
    description = "Kary Pro Colors themes, compiled for every target";
    homepage = "https://github.com/KhashayarDanesh/ProColors";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
  };
}
