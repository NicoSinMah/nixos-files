{ pkgs, ... }:
let
  sddm-theme = pkgs.fetchFromGitHub {
    owner = "Keyitdev";
    repo = "sddm-astronaut-theme";
    rev = "c10bd950544036c7418e0f34cbf1b597dae2b72f";
    sha256 = "sha256-ITufiMTnSX9cg83mlmuufNXxG1dp9OKG90VBZdDeMxw=";
  };
in
{
  services = {
    gnome.gnome-keyring.enable = true;
    blueman.enable = true;
    udisks2.enable = true;
    power-profiles-daemon.enable = true;
    xserver.enable = true;
    displayManager = {
      defaultSession = "hyprland";
      sddm = {
        enable = true;
        theme = "${sddm-theme}";
        extraPackages = with pkgs.kdePackages; [ qtmultimedia ];
      };
    };
  };

  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.hyprland.default = [
      "hyprland"
      "gtk"
    ];
  };

  programs = {
    command-not-found.enable = false;
    dconf.enable = true;
    hyprland.enable = true;
  };
}
