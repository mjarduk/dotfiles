{
  wireless ? "_first_",
  ethernet ? "_first_",
  temperaturePath ? null,
  extraDisk ? null,
  wallpaperCommand ? null,
  syncthingTray ? false
}:
{ pkgs, inputs, ... }:
{
  home-manager = {
    backupFileExtension = ".bak";
    extraSpecialArgs = {
      inherit inputs;
      homeDirectory = "/home/mjarduk";
      i3Host = {
        inherit wireless ethernet temperaturePath extraDisk wallpaperCommand syncthingTray;
      };
    };
    users.mjarduk.imports = [ ../../home/mjarduk ../../home/mjarduk/i3 ];
  };

  services.xserver = {
    enable = true;
    windowManager.i3.enable = true;
  };

  services.displayManager = {
    ly.enable = true;
    defaultSession = "none+i3";
  };

  services.udisks2.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.fcitx5-mozc ];
  };

  programs.bat.enable = true;
  environment.systemPackages = with pkgs; [
    alacritty
    dex
    dunst
    feh
    flameshot
    i3status
    keepassxc
    networkmanagerapplet
    picom
    psmisc # killall, for refreshing i3status
    pulseaudio # pactl, for the volume keybinds
    ranger
    rofi
    xscreensaver
  ];

  fonts.packages = with pkgs; [
    cozette
    noto-fonts
    twemoji-color-font
    liberation_ttf
    corefonts
    times-newer-roman
  ];

  # force fontconfig to use monochrome emoji fonts like cozette's before color emojis
  fonts.fontconfig.localConf = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <match target="pattern">
        <test name="lang" compare="contains">
          <string>und-zsye</string>
        </test>
        <edit name="color" mode="assign">
          <bool>false</bool>
        </edit>
      </match>
    </fontconfig>
  '';

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
    config.common."org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
  };

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "alacritty.desktop" ];
  };
}
