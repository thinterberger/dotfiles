# dotfiles

My NixOS + Home Manager configuration, managed with Nix flakes.

- System and most packages: **NixOS 26.11** (stable)
- `opencode`, `opencode-desktop`, `claude-code`: **nixos-unstable**

## Structure

```
flake.nix                          # inputs + nixosConfigurations.nixos
flake.lock                         # pinned revisions of all inputs
hosts/nixos/configuration.nix      # system configuration (boot, desktop, users, ...)
hosts/nixos/hardware-configuration.nix
home/himmel.nix                    # Home Manager config (user packages, dotfiles)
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

## Adding packages

Edit `home/himmel.nix`:

```nix
home.packages = [
  pkgs.ripgrep                     # stable (26.11)
  pkgs-unstable.some-unstable-pkg  # unstable
];
```
