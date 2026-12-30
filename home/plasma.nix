# KDE Plasma settings, managed with plasma-manager.
# Only deviations from the Plasma defaults are listed; everything else stays
# editable in System Settings. Values set here win again on the next rebuild/login.
{ pkgs, ... }:

{
  home.packages = [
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

  programs.plasma = {
    enable = true;

    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      wallpaperPlainColor = "0,0,0";
    };

    # Replaces all existing panels.
    panels = [
      {
        location = "bottom";
        height = 22;
        floating = true;
        hiding = "autohide";
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.pager"
          {
            name = "org.kde.plasma.taskmanager";
            config.General.launchers = ""; # nothing pinned
          }
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.systemtray"
          "org.kde.plasma.digitalclock"
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    shortcuts = {
      "services/com.mitchellh.ghostty.desktop"._launch = "Meta+Return";
      "services/toggle-aspect-ratio.desktop"._launch = "Meta+Shift+M";
    };

    configFile = {
      kdeglobals.General.BrowserApplication = "helium.desktop";
      kdeglobals.KDE.AnimationDurationFactor = 0; # no animations
      kxkbrc.Layout.Options = "caps:escape";
      kxkbrc.Layout.ResetOldOptions = true;
      kcminputrc."Libinput/1739/52823/SYNA8009:00 06CB:CE57 Touchpad".NaturalScroll = true;
      krunnerrc.General.FreeFloating = true; # centered KRunner
      kwinrc.Effect-overview.BorderActivate = 9; # no top-left hot corner
      kded5rc.Module-browserintegrationreminder.autoload = false;
      kded5rc.Module-device_automounter.autoload = false;
    };
  };
}
