{ pkgs, inputs, ... }: {
  environment.systemPackages = with pkgs; [
    syncthingtray
    overskride


    obsidian

    vlc
    obs-studio
    qbittorrent

    libreoffice
    inkscape

    yubikey-manager

    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
