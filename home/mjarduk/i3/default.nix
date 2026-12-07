{ lib, pkgs, osConfig, i3Host, ... }:
let
  i3status-peak-wrapper = pkgs.writeShellApplication {
    name = "i3status-peak-wrapper";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      # DeepSeek peak hours: 01:00-04:00 and 06:00-10:00 UTC, Mon-Fri.

      peak_block() {
        local now today dow hour label color
        local offset d datestr th cand next_epoch left h m s

        now=$(date -u +%s)
        today=$(date -u -d "@$now" +%Y-%m-%d)
        dow=$(date -u -d "@$now" +%u)
        hour=$((10#$(date -u -d "@$now" +%H)))

        if (( dow >= 1 && dow <= 5 )) && { (( hour >= 1 && hour < 4 )) || (( hour >= 6 && hour < 10 )); }; then
          label="PEAK"
          color="#eb6f92"
        else
          label="OFF-PEAK"
          color="#3e8fb0"
        fi

        # Find the next transition instant (weekday, 01:00/04:00/06:00/10:00 UTC).
        # A 4-day search window covers the widest gap: Fri 10:00 -> Mon 01:00.
        next_epoch=""
        for offset in 0 1 2 3; do
          read -r d datestr <<< "$(date -u -d "$today +$offset day" +'%u %Y-%m-%d')"
          (( d < 1 || d > 5 )) && continue
          for th in 01 04 06 10; do
            cand=$(date -u -d "$datestr ''${th}:00:00" +%s)
            if (( cand > now )) && { [[ -z $next_epoch ]] || (( cand < next_epoch )); }; then
              next_epoch=$cand
            fi
          done
        done

        left=$(( next_epoch - now ))
        h=$(( left / 3600 ))
        m=$(( (left % 3600) / 60 ))
        s=$(( left % 60 ))

        printf '{"full_text":"🐬 %s (%d:%02d:%02d left)","color":"%s"}' "$label" "$h" "$m" "$s" "$color"
      }

      read -r header
      printf '%s\n' "$header"
      read -r opening
      printf '%s\n' "$opening"

      while IFS= read -r line; do
        prefix=""
        json=$line
        if [[ $line == ,* ]]; then
          prefix=","
          json=''${line:1}
        fi
        block=$(peak_block)
        printf '%s%s\n' "$prefix" "$(jq -c --argjson b "$block" '[$b] + .' <<< "$json")"
      done
    '';
  };
  inherit (i3Host) wallpaperCommand syncthingTray wireless ethernet temperaturePath extraDisk;

  temperatureBlock = lib.optionalString (temperaturePath != null) ''
    cpu_temperature 0 {
            format = "%degrees°C"
            path = "${temperaturePath}"
    }
  '';
  extraDiskBlock = lib.optionalString (extraDisk != null) ''
    disk "${extraDisk}" {
            format = "${builtins.baseNameOf extraDisk} %avail"
    }
  '';
  i3Config = builtins.replaceStrings
    [ "@wallpaperCommand@" "@syncthingTray@" ]
    [
      (lib.optionalString (wallpaperCommand != null) "exec --no-startup-id ${wallpaperCommand}")
      (lib.optionalString syncthingTray "exec --no-startup-id syncthingtray")
    ]
    (builtins.readFile ./config);

  swayConfig = builtins.replaceStrings
    [
      "exec --no-startup-id feh --bg-fill ~/.config/i3/wallpaper.jpg"
      "exec --no-startup-id picom"
      "exec --no-startup-id xscreensaver --no-splash"
      "tiling_drag modifier titlebar"
      "xscreensaver-command -lock"
      "exec --no-startup-id flameshot gui"
      "bindsym $mod+Shift+r restart"
      "i3-nagbar"
      "Do you really want to exit i3? This will end your X session."
      "Yes, exit i3"
      "i3-msg exit"
      "exec --no-startup-id "
    ]
    [
      ''exec sh -c 'test ! -r "$HOME/.config/i3/wallpaper.jpg" || exec ${pkgs.swaybg}/bin/swaybg -i "$HOME/.config/i3/wallpaper.jpg" -m fill' ''
      ""
      ""
      ""
      "swaylock -f"
      ''exec sh -c 'region=$(${pkgs.slurp}/bin/slurp) && ${pkgs.grim}/bin/grim -g "$region" - | ${pkgs.wl-clipboard}/bin/wl-copy' ''
      "bindsym $mod+Shift+r reload"
      "swaynag"
      "Do you really want to exit Sway?"
      "Yes, exit Sway"
      "swaymsg exit"
      "exec "
    ]
    i3Config;
in {
  imports = [ ./shell.nix ./termfilechooser.nix ];

  xdg.configFile."i3/config".text = i3Config;
  xdg.configFile."sway/config" = lib.mkIf osConfig.programs.sway.enable {
    text = swayConfig + "\ninclude /etc/sway/config.d/*\n";
  };

  xdg.configFile."i3status/config".text = builtins.replaceStrings
    [ "@wireless@" "@ethernet@" "@temperatureOrder@" "@extraDiskOrder@" "@temperatureBlock@" "@extraDiskBlock@" ]
    [
      wireless
      ethernet
      (lib.optionalString (temperaturePath != null) ''order += "cpu_temperature 0"'')
      (lib.optionalString (extraDisk != null) ''order += "disk ${extraDisk}"'')
      temperatureBlock
      extraDiskBlock
    ]
    (builtins.readFile ./config_status);
  home.packages = [ i3status-peak-wrapper ];
}
