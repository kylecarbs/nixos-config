{ config, lib, pkgs, ... }:

let
  cfg = config.kyle.gui;
  status = pkgs.writeScriptBin "waybar_status" (
    "#!${pkgs.python3}/bin/python3\n" + builtins.readFile ../bin/waybar_status.py
  );
in
{
  config = lib.mkIf (cfg.bar == "waybar") {
    home-manager.users.kyle.programs.waybar = {
      enable = true;
      # Sway owns the bar process through swaybar_command.
      systemd.enable = false;
      settings.mainBar = {
        id = "bar-0";
        ipc = true;
        position = "top";
        layer = "bottom";
        height = if cfg.swayBarHeight == null then 22 else cfg.swayBarHeight;
        spacing = 0;
        "modules-left" = [ "sway/workspaces" "sway/mode" ];
        "modules-right" = [ "custom/prs" "battery" "custom/disk" "cpu" "custom/memory" "clock" "wireplumber" "tray" ];

        "sway/workspaces" = {
          format = "{value}";
          "all-outputs" = false;
          "disable-scroll-wraparound" = true;
          "disable-markup" = true;
          tooltip = false;
        };
        "sway/mode" = {
          format = "{}";
          tooltip = false;
        };
        "custom/prs" = {
          exec = "mypulls";
          format = "prs: {}";
          interval = 150;
          "exec-on-event" = false;
          "on-click-right" = "xdg-open https://github.com/pulls/review-requested";
          tooltip = false;
        };
        battery = {
          bat = "BAT0";
          format = "bat: {capacity}% {power:.1f}W";
          interval = 5;
          states = {
            warning = 29;
            critical = 9;
          };
        };
        "custom/disk" = {
          exec = "${status}/bin/waybar_status disk";
          "return-type" = "json";
          interval = 5;
          tooltip = false;
        };
        cpu = {
          format = "cpu: {usage}%";
          interval = 5;
          states.warning = 25;
          tooltip = false;
        };
        "custom/memory" = {
          exec = "${status}/bin/waybar_status memory";
          "return-type" = "json";
          interval = 5;
          tooltip = false;
        };
        clock = {
          format = "{:%H:%M:%S %Z}";
          interval = 1;
          tooltip = false;
        };
        wireplumber = {
          format = "{icon}";
          "format-muted" = "🔇";
          "format-icons" = [ "🔈" "🔉" "🔊" ];
          "tooltip-format" = "{node_name}: {volume}%";
          "scroll-step" = 5;
          "max-volume" = 100;
          "on-click" = lib.getExe pkgs.pwvucontrol;
          "on-click-right" = "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        tray = {
          "icon-size" = 11;
          spacing = 3;
          "reverse-direction" = true;
        };
      };
      style = builtins.readFile ./config/waybar.css;
    };
  };
}
