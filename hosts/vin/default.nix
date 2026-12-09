{ inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
    ./packages.nix
    ./services.nix
    ./asistente.nix
    ../../modules/nixos
  ];

  networking = {
    hostName = "vin";
    extraHosts = ''
      46.101.172.11   pes6gate-ec.winning-eleven.net
      46.101.172.11   we9stun.winning-eleven.net
    '';
  };

  powerManagement.enable = true;
  services.logind.settings.Login = {
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  nixpkgs.config.permittedInsecurePackages = [
    "dotnet-runtime-6.0.36"
    "dotnet-sdk-wrapped-6.0.428"
    "dotnet-sdk-6.0.428"
    "qtwebengine-5.15.19"
  ];

  nixpkgs.overlays = [ inputs.templ.overlays.default ];

  system.autoUpgrade.enable = true;
  system.autoUpgrade.allowReboot = true;
  system.stateVersion = "23.11";
}
