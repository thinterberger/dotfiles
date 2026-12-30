# dotfiles

My NixOS + Home Manager configuration, managed with Nix flakes.

- System and most packages: **NixOS 26.11** (stable)
- `opencode`, `opencode-desktop`, `claude-code`, `google-chrome`, `anomaly-hex`: **nixos-unstable**
- `helium` browser: third-party flake
  [`schembriaiden/helium-browser-nix-flake`](https://github.com/schembriaiden/helium-browser-nix-flake),
  exposed through its overlay as `pkgs.helium`
- KDE Plasma settings: [`plasma-manager`](https://github.com/nix-community/plasma-manager),
  configured in `home/plasma.nix`

## Structure

```
flake.nix                          # inputs + nixosConfigurations.nixos
flake.lock                         # pinned revisions of all inputs
hosts/nixos/configuration.nix      # system configuration (boot, desktop, users, ...)
hosts/nixos/hardware-configuration.nix
home/himmel.nix                    # Home Manager config (user packages, dotfiles)
home/plasma.nix                    # KDE Plasma settings (plasma-manager)
templates/expo/                    # project template: Expo + Android emulator dev shell
ublock_filter/                     # misc dotfiles (not managed by Home Manager)
```

- `configuration.nix` is the system layer, imported by `flake.nix`.
- `home/himmel.nix` is the user layer for `himmel`, applied through Home Manager as a NixOS module.
- `pkgs` is the stable package set; `pkgs-unstable` is passed into both `configuration.nix` and `home/himmel.nix` for selecting unstable packages.

## Usage

Apply the configuration:

```bash
sudo nixos-rebuild switch --flake ~/dotfiles#nixos
```

Build without activating:

```bash
nixos-rebuild build --flake ~/dotfiles#nixos
```

Update inputs (creates new `flake.lock`):

```bash
nix flake update                      # update everything
nix flake update nixpkgs-unstable     # update only unstable
```

Roll back:

```bash
sudo nixos-rebuild switch --rollback
```

## Expo / Android development

`templates/expo` is a per-project dev shell with Node.js, JDK 17, the Android SDK and the
emulator, without Android Studio. Its versions match Expo SDK 58.

New project (skip the first line for an existing one):

```bash
nix shell nixpkgs#nodejs_24 -c npx create-expo-app@latest my-app --template default@sdk-58
cd my-app
nix flake init -t ~/dotfiles#expo
echo .direnv >> .gitignore
git add flake.nix flake.lock .envrc
direnv allow                          # or: nix develop
```

Create the virtual device (once per machine). `avdmanager` turns the GPU and the
laptop keyboard off by default:

```bash
echo no | avdmanager create avd -n expo -k "system-images;android-36;google_apis;x86_64" -d pixel_8
sed -i 's/^hw.keyboard *=.*/hw.keyboard=yes/; s/^hw.gpu.enabled *=.*/hw.gpu.enabled=yes/; s/^hw.gpu.mode *=.*/hw.gpu.mode=host/' \
  ~/.android/avd/expo.avd/config.ini
```

Daily use (Expo starts the emulator if it is not running):

```bash
npx expo install expo-dev-client      # once per project
npx expo run:android                  # first run and after native changes
npx expo start --android              # JavaScript/TypeScript changes only
```

If Gradle reports that the SDK directory is not writable, it wants a version that is
missing from the project's `flake.nix`. Add it there and reload the shell.

## Adding packages

Edit `home/himmel.nix`:

```nix
home.packages = [
  pkgs.ripgrep                     # stable (26.11)
  pkgs-unstable.some-unstable-pkg  # unstable
  pkgs.helium                      # via overlay from the helium flake
];
```

Third-party flake inputs are pinned in `flake.lock`; update them (after reviewing
what changed upstream) with `nix flake update helium`.
