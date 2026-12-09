{ pkgs, ... }:
{
  networking = {
    firewall = {
      enable = false;
      allowedTCPPorts = [
        8384
        22000
      ];
      allowedUDPPorts = [
        22000
        21027
      ];
    };
    networkmanager.enable = true;
    networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
  };

  services.tailscale.enable = true;
}
