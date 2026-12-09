{ pkgs, ... }:
{
  services = {
    postgresql = {
      enable = true;
      package = pkgs.postgresql_16;
      enableTCPIP = true;
      settings.listen_addresses = "*";
      authentication = pkgs.lib.mkOverride 10 ''
        local all  all                 trust
        host  all  all  127.0.0.1/32   trust
      '';
    };

    openssh = {
      enable = true;
      ports = [ 22 ];
      settings.PasswordAuthentication = true;
    };
  };
}
