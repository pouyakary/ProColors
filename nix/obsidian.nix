{
  kary-pro-colors,
  runCommandLocal,
}:

# Obsidian only reads themes from inside a vault, so this is for linking there.
runCommandLocal "kary-pro-colors-obsidian-${kary-pro-colors.version}"
  {
    meta = kary-pro-colors.meta // {
      description = "Kary Pro Colors theme for Obsidian";
    };
  }
  ''
    mkdir -p $out/share/obsidian
    cp -r ${kary-pro-colors}/share/kary-pro-colors/obsidian $out/share/obsidian/themes
  ''
