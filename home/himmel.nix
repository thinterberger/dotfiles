{ pkgs, pkgs-unstable, ... }:

{
  imports = [ ./plasma.nix ];

  home.username = "himmel";
  home.homeDirectory = "/home/himmel";
  home.stateVersion = "26.11";

  home.packages = [
    # From stable (NixOS 26.11)
    pkgs.neovim
    pkgs.keepassxc
    pkgs.nextcloud-client
    pkgs.localsend
    pkgs.signal-desktop
    pkgs.zed-editor
    pkgs.ghostty
    pkgs.proton-vpn-cli
    pkgs.kdePackages.kate
    pkgs.tor-browser
    pkgs.bun
    pkgs.fastfetch

    # From third-party flake (overlay in configuration.nix)
    pkgs.helium

    # From unstable (nixos-unstable)
    pkgs-unstable.opencode
    pkgs-unstable.opencode-desktop
    pkgs-unstable.claude-code
    pkgs-unstable.google-chrome
    pkgs-unstable.anomaly-hex
  ];

  # Example of a simple declarative program configuration
  programs.git = {
    enable = true;
    settings.init.defaultBranch = "main";
  };
}
