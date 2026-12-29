{ lib, pkgs, pkgs-unstable, ... }:

{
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

    # Toggle the laptop display between its native 16:10 and 16:9 modes.
    (pkgs.writeShellApplication {
      name = "toggle-aspect-ratio";
      runtimeInputs = [ pkgs.kdePackages.kscreen ];
      text = ''
        # Look up the first enabled output and its current geometry.
        info="$(kscreen-doctor -o | sed -r 's/\x1B\[[0-9;]*[mK]//g')"
        output="$(awk '
          $1 == "Output:" { current = $3 }
          $1 == "enabled" { print current; exit }
        ' <<< "$info")"
        geometry="$(awk -v output="$output" '
          $1 == "Output:" { active = ($3 == output); next }
          $1 == "Geometry:" && active { print $3; exit }
        ' <<< "$info")"

        case "$geometry" in
          1920x1200) mode="1920x1080@60" ;;
          1920x1080) mode="1920x1200@60" ;;
          *)
            echo "toggle-aspect-ratio: unexpected geometry '$geometry' on output '$output'" >&2
            exit 1
            ;;
        esac

        kscreen-doctor "output.$output.mode.$mode"
      '';
    })

    # From third-party flake (overlay in configuration.nix)
    pkgs.helium

    # From unstable (nixos-unstable)
    pkgs-unstable.opencode
    pkgs-unstable.opencode-desktop
    pkgs-unstable.claude-code
    pkgs-unstable.google-chrome
  ];

  # Application entry so KDE can bind a global shortcut to toggle-aspect-ratio.
  xdg.desktopEntries.toggle-aspect-ratio = {
    name = "Toggle Aspect Ratio";
    comment = "Switch the display between 16:10 (1920x1200) and 16:9 (1920x1080)";
    exec = "toggle-aspect-ratio";
    terminal = false;
    categories = [ "Utility" ];
    noDisplay = true;
  };

  # KDE global shortcuts (merged into kglobalshortcutsrc instead of replacing it).
  home.activation.kdeShortcuts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    kwriteconfig6="${pkgs.kdePackages.kconfig}/bin/kwriteconfig6"
    "$kwriteconfig6" --file "$HOME/.config/kglobalshortcutsrc" \
      --group services --group com.mitchellh.ghostty.desktop \
      --key _launch "Meta+Return"
    "$kwriteconfig6" --file "$HOME/.config/kglobalshortcutsrc" \
      --group services --group toggle-aspect-ratio.desktop \
      --key _launch "Meta+Shift+M"
  '';

  # Example of a simple declarative program configuration
  programs.git = {
    enable = true;
    settings.init.defaultBranch = "main";
  };
}
