{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    audacious
  ];
}
