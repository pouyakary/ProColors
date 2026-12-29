# Building and installing Pro Colors from Source

## Without Nix

### Get themeX
With Homebrew, on macOS or Linux:

```sh
brew tap khashayardanesh/themex https://github.com/KhashayarDanesh/themeX.git
brew install --HEAD khashayardanesh/themex/themex
```

From source (needs Git, Make and Go 1.23.5 or later):

```sh
git clone https://github.com/KhashayarDanesh/themeX.git ../themeX
make -C ../themeX
sudo make -C ../themeX install
```

This installs to `/usr/local/bin`.

### Build the theme
From the root of this repository:

```sh
themex pro-colors.themeX
```

Output goes to `builds/vscode`, `builds/obsidian` and `builds/plasma`.

### What goes where
| File                                    | Contents                                                          |
|:----------------------------------------|:------------------------------------------------------------------|
| `pro-colors.themeX/theme.yml`           | Colors and syntax rules shared by every target                    |
| `pro-colors.themeX/overlays/vscode.yml` | Window colors and extension metadata that only VS Code needs      |
| `pro-colors.themeX/overlays/vscode/`    | Files copied into the extension: icons, README, changelog, license |
| `tools/icon-builder.mjs`                | Generates `icons-pro-colors.json`. Run it after changing its lists |

The extension has its own version, in `overlays/vscode.yml`.

### Edit the theme
The first lines of `theme.yml` and `overlays/vscode.yml` link to themeX's JSON schemas. In VS Code, the [YAML extension](https://marketplace.visualstudio.com/items?itemName=redhat.vscode-yaml) uses them to complete keys and mark mistakes.

The schemas do not check that a color such as `.blue` exists. For that, run:

```sh
themex test pro-colors.themeX
```

### Install the VS Code theme
Packaging the extension needs [Node.js](https://nodejs.org):

```sh
cd builds/vscode
npx @vscode/vsce package
code --install-extension *.vsix
```

Then run __Preferences: Color Theme__ from the Command Palette and pick __Kary Pro Colors__.

### Install the Plasma theme
```sh
mkdir -p ~/.local/share/plasma
cp -r builds/plasma/color-schemes ~/.local/share/
cp -r builds/plasma/desktoptheme builds/plasma/look-and-feel ~/.local/share/plasma/
```

Then pick __Kary Pro Colors__ in System Settings, under Global Theme or Colors.

### Install in an Obsidian vault
1. Build the theme.
2. In your vault, create `.obsidian/themes/Kary Pro Colors`. The name must match exactly. To see `.obsidian`, you may need to show hidden files (`Cmd+Shift+.` on macOS, often `Ctrl+H` on Linux).
3. Copy `manifest.json` and `theme.css` from `builds/obsidian/Kary Pro Colors/` into it.

Result:

```
your-vault/
└── .obsidian/
    └── themes/
        └── Kary Pro Colors/
            ├── manifest.json
            └── theme.css
```

Or run all three steps from the repository root (macOS or Linux):

```sh
themex pro-colors.themeX
dest="/path/to/your-vault/.obsidian/themes/Kary Pro Colors"
mkdir -p "$dest" && cp "builds/obsidian/Kary Pro Colors/"* "$dest"
```

To update, repeat these steps and restart Obsidian.

## With Nix

The flake compiles Pro Colors with [themeX](https://github.com/KhashayarDanesh/themeX). `kary-pro-colors` is the default package, and the other two take their files from it.

| Package           | Overlay attribute          | Contents                                              |
|:------------------|:---------------------------|:------------------------------------------------------|
| `kary-pro-colors` | `kary-pro-colors`          | Every compiled target, under `share/kary-pro-colors/` |
| `plasma`          | `kary-pro-colors-plasma`   | Plasma color schemes, Plasma styles and global themes |
| `obsidian`        | `kary-pro-colors-obsidian` | The Obsidian theme, under `share/obsidian/themes/`    |

### Build

```sh
nix build              # everything
nix build .#plasma      # Plasma
nix build .#obsidian    # Obsidian
```

### Install

#### NixOS
Add the flake to your inputs:

```nix
inputs.pro-colors = {
  url = "github:KhashayarDanesh/ProColors";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then, in a module that receives `inputs` (for example through `specialArgs`):

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.pro-colors.overlays.default ];
  environment.systemPackages = [ pkgs.kary-pro-colors-plasma ];
}
```

After rebuilding, pick __Kary Pro Colors__ in Plasma's System Settings, under Global Theme or Colors.

#### Obsidian with Home Manager
Obsidian only reads themes from inside a vault. This needs the overlay above in Home Manager's `pkgs`. Replace `Documents/Notes` with your vault's path, relative to your home directory:

```nix
home.file."Documents/Notes/.obsidian/themes/Kary Pro Colors".source =
  "${pkgs.kary-pro-colors-obsidian}/share/obsidian/themes/Kary Pro Colors";
```

Then [enable the theme in Obsidian](#enable-in-obsidian).

### Development
`nix develop` opens a shell with `themex`. To build every target, including VS Code, into `builds/`:

```sh
nix develop -c themex pro-colors.themeX
```

The Nix expressions for the packages are in [`nix/`](nix/).

## Enable in Obsidian

1. Open the vault in Obsidian. If it was already open, restart Obsidian.
2. Go to **Settings → Appearance**.
3. Under **Themes**, select **Kary Pro Colors**.

To switch between light and dark, change **Base color scheme** on the same page.
