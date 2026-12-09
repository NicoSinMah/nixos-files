{
  inputs,
  outputs,
  pkgs,
  config,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  users.users.vaz = {
    isNormalUser = true;
    description = "ヴァイオレット・エヴァーガーデン";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "adbusers"
    ];
    packages = [
      pkgs.home-manager
    ];
  };

  users.extraGroups.vboxusers.members = [ "user-with-access-to-virtualbox" ];

  home-manager.extraSpecialArgs = { inherit inputs outputs; };
  home-manager.users.vaz = import ../../home/gleipnir/${config.networking.hostName}.nix;
}
