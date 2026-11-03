{ config, pkgs, ... }:
{
  services.hyprpolkitagent.enable = true;

  imports = [
    ./waybar.nix
    ./hyprlock.nix
    ./wlogout.nix
  ];

  home = {
    packages = with pkgs; [
      grim
      slurp
      hyprshot
      hyprsunset
      wl-clipboard
      hyprsunset
      awww
      rofi
    ];
    sessionVariables = {
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      ENABLE_VKBASALT = "1";
      LIBVA_DRIVER_NAME = "nvidia";
      WLR_NO_HARDWARE_CURSORS = "1";
      HYPRSHOT_DIR = "/home/${config.home.username}/Pictures/Screenshots";
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "lua";
    settings = { };
    extraLuaFiles.settings = ./settings.lua;
  };
}
