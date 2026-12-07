{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    ffmpeg-full
    p7zip
  ];
}
