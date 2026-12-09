{ pkgs, inputs, ... }:
{
  imports = [ inputs.boosteroid.nixosModules.default ];

  programs = {
    boosteroid = {
      enable = true;
      package =
        inputs.boosteroid.packages.${pkgs.stdenv.hostPlatform.system}.boosteroid.overrideAttrs
          (_: {
            src = pkgs.fetchurl {
              curlOpts = "--user-agent 'Mozilla/5.0'";
              url = "https://boosteroid.com/linux/installer/boosteroid-install-x64.deb";
              hash = "sha256-vhAIaG14o8D/26D2zd0V7b4tIAAbWZ7MtbVH7mMy/lE=";
            };
          });
      videoDecoder = "vaapi";
      extraEnv = {
        LIBVA_DRIVER_NAME = "radeonsi";
        LIBVA_DRIVERS_PATH = "/run/opengl-driver/lib/dri";
        LD_LIBRARY_PATH = "/run/opengl-driver/lib";
      };
    };
    coolercontrol.enable = true;
    gamemode.enable = true;
    gamescope = {
      enable = true;
      capSysNice = true;
    };
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
  };

  virtualisation.docker.enable = true;
  virtualisation.virtualbox.host.enable = true;
}
