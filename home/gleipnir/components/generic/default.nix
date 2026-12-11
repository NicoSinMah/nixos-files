{
  lib,
  config,
  pkgs,
  ...
}:
let
  variant = "mocha";
  accent = "mauve";
  kvantumThemePackage = pkgs.catppuccin-kvantum.override { inherit variant accent; };
  adoCursorPackage = pkgs.runCommand "ado-setmawruu-cursor" { } ''
    mkdir -p $out/share/icons
    ln -s ${config.home.homeDirectory}/.local/share/ado-cursor/AdoSetmawruu $out/share/icons/AdoSetmawruu
  '';
in
{
  imports = [ ../cli ];

  fonts.fontconfig.enable = true;

  qt = {
    enable = true;
    platformTheme.name = "kvantum";
    style.name = "kvantum";
  };

  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = (
        pkgs.catppuccin-papirus-folders.override {
          accent = "${accent}";
          flavor = "${variant}";
        }
      );
    };
    theme = {
      name = "catppuccin-mocha-mauve-standard";
      package = (
        pkgs.catppuccin-gtk.override {
          accents = [ "${accent}" ];
          variant = "${variant}";
        }
      );
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
    };
    gtk4.theme = config.gtk.theme;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = config.gtk.theme.name;
  };

  home = {
    pointerCursor = {
      enable = true;
      gtk.enable = true;
      package = adoCursorPackage;
      name = "AdoSetmawruu";
      size = 48;
    };
    username = lib.mkDefault "vaz";
    homeDirectory = lib.mkDefault "/home/${config.home.username}";
    stateVersion = "23.11";
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      TERMINAL = "kitty";
    };
    packages = with pkgs; [
      awatcher
      nerd-fonts.jetbrains-mono
      librsvg
      (catppuccin-kvantum.override {
        accent = "${accent}";
        variant = "${variant}";
      })
    ];
  };

  xdg.configFile = {
    "Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=catppuccin-${variant}-${accent}
    '';

    # The important bit is here, links the theme directory from the package to a directory under `~/.config`
    # where Kvantum should find it.
    "Kvantum/catppuccin-${variant}-${accent}".source =
      "${kvantumThemePackage}/share/Kvantum/catppuccin-${variant}-${accent}";
  };

  xdg.desktopEntries = {
    obsidian = {
      categories = [ "Office" ];
      comment = "Knowledge base";
      exec = "fish -c obsidian %u";
      icon = "obsidian";
      mimeType = [ "x-scheme-handler/obsidian" ];
      name = "Obsidian";
      type = "Application";
    };
  };

  # xdg.mimeApps = {
  #   enable = true;
  #   defaultApplications = {
  #     "image/jpeg" = "org.gnome.Loupe.desktop";
  #     "image/png" = "org.gnome.Loupe.desktop";
  #     "image/webp" = "org.gnome.Loupe.desktop";
  #     "image/gif" = "org.gnome.Loupe.desktop";
  #     "image/tiff" = "org.gnome.Loupe.desktop";
  #   };
  # };

  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    home-manager.enable = true;
    git.enable = true;

    ##neovim = {
    #  enable = true;
    #  extraLuaPackages = ps: [ ps.magick ];
    #  extraPackages = [ pkgs.imagemagick ];
    #};

    obs-studio = {
      enable = true;
      package = pkgs.obs-studio.override { cudaSupport = true; };
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vkcapture
      ];
    };

    # mpv = {
    #   enable = true;

    #   package = (
    #     pkgs.mpv-unwrapped.wrapper {
    #       scripts = with pkgs.mpvScripts; [
    #         mpvacious
    #       ];

    #       mpv = pkgs.mpv-unwrapped;
    #     }
    #   );
    # };
  };

  services = {
    clipse = {
      enable = true;
      settings = {
        maxHistory = 200;
        imageDisplay = {
          type = "kitty";
          scaleX = 25;
          scaleY = 25;
          heightCut = 14;
        };
      };
    };
    activitywatch = {
      enable = true;
      watchers = {
        awatcher = {
          package = pkgs.awatcher;
          executable = "awatcher";
        };
      };
    };
  };
}
