{ settings, pkgs, config, home-manager, ... }:
{
  imports = [
    home-manager.nixosModules.home-manager
    (import ../common/i3-desktop.nix {
      wireless = "wlp2s0";
      ethernet = "enp3s0";
      temperaturePath = "/sys/class/thermal/thermal_zone1/temp";
      extraDisk = "/mnt/drive_b";
      wallpaperCommand = "/mnt/drive_b/Projects/Misc/wallpaper/result/bin/lion -s 2";
      syncthingTray = true;
    })
    ./packages
    ./ntc.nix
    ./overlays.nix
    ./nix-ld.nix
  ];

  nixpkgs.overlays = [ (final: prev: {
    inherit (prev.lixPackageSets.stable)
      nixpkgs-review
      nix-eval-jobs
      nix-fast-build
      colmena;
  }) ];

  nix.package = pkgs.lixPackageSets.stable.lix;
  nix.settings = {
    http-connections = 128;
    connect-timeout = 5;
    narinfo-cache-negative-ttl = 0;
    substituters = [
      "https://nix-community.cachix.org"
      "https://cache.nixos.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  networking.networkmanager.enable = true;

  services.syncthing = {
    enable = true;
    user = "mjarduk";
    group = "users";
    dataDir = "/home/mjarduk";
    configDir = "/home/mjarduk/.local/state/syncthing";
    openDefaultPorts = true;
  };

  time.timeZone = "Europe/Moscow";

  services.xserver.videoDrivers = [ "nvidia" ];

  services.openssh.enable = true;
  services.openssh.openFirewall = true;

  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.blueman.enable = true;

  hardware.enableRedistributableFirmware = true;

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  services.printing = {
    enable = true;
    drivers = [ pkgs.hplipWithPlugin ];
  };

  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.hplipWithPlugin ];
  };

  programs.direnv.enable = true;
  nixpkgs.config.allowUnfree = true;

  services.pcscd.enable = true;
  services.udev.packages = with pkgs; [ libfido2 yubikey-personalization hplipWithPlugin ];
  users.groups.plugdev = { };
  users.users.${settings.username}.extraGroups = [ "plugdev" "lp" "scanner" ];
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="1050", OWNER="pcscd", MODE="0660"
  '';

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-rofi;
  };

  systemd.tmpfiles.rules = [
    "L+ /usr/lib/dri - - - - /run/opengl-driver/lib/dri"
  ];

  virtualisation.virtualbox.host.enable = true;
  virtualisation.virtualbox.host.enableExtensionPack = true;

  users.extraGroups.vboxusers.members = [ "mjarduk" ];
  users.extraGroups.docker.members = [ "mjarduk" ];

  virtualisation.docker = {
    enable = true;
  };
}
