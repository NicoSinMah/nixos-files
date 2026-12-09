{ pkgs, ... }:
{
  systemd.user.services.ytm-supabase-bridge = {
    description = "Pear Desktop to Supabase Rich Presence Bridge";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      WorkingDirectory = "/home/vaz/.config/ytm-supabase-bridge";
      ExecStart = "${pkgs.nodejs}/bin/node /home/vaz/.config/ytm-supabase-bridge/index.js";
      Restart = "always";
      RestartSec = "10s";
    };
  };

  systemd.services.discord-presence-bot = {
    description = "Discord presence bot";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.nodejs_22}/bin/node index.js";
      WorkingDirectory = "/home/vaz/workspace/vaz/discord-presence-bot";
      EnvironmentFile = "/home/vaz/workspace/vaz/discord-presence-bot/.env";
      User = "vaz";
      Restart = "always";
      RestartSec = 5;
    };
  };
}
