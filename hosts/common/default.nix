{ pkgs, settings, lib, ... }:
{
  nix = {
    settings = {
      max-jobs = "auto";
      auto-optimise-store = true;
    };

    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 3d";
    };

    extraOptions = ''
      experimental-features = nix-command flakes flake-self-attrs
    '';
  };

  networking.hostName = settings.hostname;

  security.sudo.wheelNeedsPassword = false;

  users.defaultUserShell = pkgs.zsh;
  users.mutableUsers = false;
  users.users.${settings.username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = settings.sshPubkeys;
    hashedPassword = settings.password;
  };

  programs.zsh = {
    enable = true;
    ohMyZsh = {
      enable = true;
      theme = "imajes";
      plugins = [
        "git"
      ];
    };

    shellAliases = {
      switch = "nixos-rebuild switch --flake /etc/nixos#${settings.hostname}; omz reload";
    };
  };

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
  ];

  services.fstrim.enable = settings.bareMetal or false;
  services.journald.settings.Journal = {
    "SystemMaxUse" = "500M";
    "MaxRetentionSec" = "1month";
  };

  powerManagement.cpuFreqGovernor = lib.mkIf (settings.bareMetal or false) "performance";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.tmp.useTmpfs = true;
  boot.tmp.tmpfsSize = "25%";

  boot.kernelParams = lib.optionals (!(settings.bareMetal or false)) [
    "elevator=none"
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
    "vm.dirty_ratio" = 10;
    "vm.dirty_background_ratio" = 5;
    "vm.dirty_expire_centisecs" = 1500;
    "vm.dirty_writeback_centisecs" = 500;
    "net.core.somaxconn" = 4096;
  } // lib.optionalAttrs (settings.bareMetal or false) {
    "kernel.sched_migration_cost_ns" = 5000000;
  };

  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "25.11";
}
