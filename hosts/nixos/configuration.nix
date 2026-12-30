# System-wide NixOS configuration.
# User-level configuration (packages, dotfiles) lives in home.nix.

{ config, pkgs, pkgs-unstable, helium, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Enable flakes and the new nix command.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Third-party flake overlay: exposes `pkgs.helium` from the helium flake.
  nixpkgs.overlays = [ helium.overlays.default ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-42328600-e37d-4c2f-b4db-f21542a316d2".device = "/dev/disk/by-uuid/42328600-e37d-4c2f-b4db-f21542a316d2";
  networking.hostName = "nixos";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Vienna";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_AT.UTF-8";
    LC_IDENTIFICATION = "de_AT.UTF-8";
    LC_MEASUREMENT = "de_AT.UTF-8";
    LC_MONETARY = "de_AT.UTF-8";
    LC_NAME = "de_AT.UTF-8";
    LC_NUMERIC = "de_AT.UTF-8";
    LC_PAPER = "de_AT.UTF-8";
    LC_TELEPHONE = "de_AT.UTF-8";
    LC_TIME = "de_AT.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Do not pull in KDE PIM (KMail, Kontact, Akonadi, ...).
  programs.kde-pim.enable = false;

  # Optional KDE applications from the Plasma 6 module that are not needed.
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    discover
    elisa
    khelpcenter
    krdp
    plasma-keyboard
    qrca
    qtvirtualkeyboard
    union
  ];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "de";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # Packages for this user are installed via Home Manager (see home.nix).
  users.users."himmel" = {
    isNormalUser = true;
    description = "himmel";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Start ssh-agent on login and export SSH_AUTH_SOCK.
  programs.ssh.startAgent = true;

  # Load per-project dev shells (.envrc) automatically; includes nix-direnv.
  programs.direnv.enable = true;

  # NetBird VPN client daemon + CLI.
  services.netbird.enable = true;
  services.netbird.ui.enable = false;

  # Keeps DNS working with NetBird after switching Wi-Fi networks.
  services.resolved.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # This value defines the first version of NixOS installed on this machine.
  system.stateVersion = "26.11";
}
