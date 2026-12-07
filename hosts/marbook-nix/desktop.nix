{ inputs, pkgs, ... }:
{
  imports = [
    inputs.home-manager-unstable.nixosModules.home-manager
    (import ../common/i3-desktop.nix { })
  ];

  home-manager.useGlobalPkgs = true;
  nixpkgs.config.allowUnfree = true;

  programs.zsh.enable = true;
  users.users.mjarduk.shell = pkgs.zsh;
}
