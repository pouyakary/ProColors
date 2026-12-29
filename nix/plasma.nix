{
  kary-pro-colors,
  runCommandLocal,
}:

runCommandLocal "kary-pro-colors-plasma-${kary-pro-colors.version}"
  {
    meta = kary-pro-colors.meta // {
      description = "Kary Pro Colors themes for KDE Plasma";
    };
  }
  ''
    builds=${kary-pro-colors}/share/kary-pro-colors

    mkdir -p $out/share/plasma
    cp -r $builds/plasma/color-schemes $out/share/
    cp -r $builds/plasma/desktoptheme $builds/plasma/look-and-feel $out/share/plasma/
  ''
