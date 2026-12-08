{
  pkgs,
  inputs,
  outputs,
  lib,
  config,
  ...
}:
let
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
  sddm-theme = pkgs.fetchFromGitHub {
    owner = "Keyitdev";
    repo = "sddm-astronaut-theme";
    rev = "c10bd950544036c7418e0f34cbf1b597dae2b72f";
    sha256 = "sha256-ITufiMTnSX9cg83mlmuufNXxG1dp9OKG90VBZdDeMxw=";
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./common/users/gleipnir
    ./common/generic
    ./asistente.nix
    inputs.home-manager.nixosModules.home-manager
    inputs.boosteroid.nixosModules.default
  ];

  home-manager.extraSpecialArgs = { inherit inputs outputs; };

  # Hibernation
  # boot.kernelParams = [ "resume=/dev/disk/by-label/swap" ];
  # boot.resumeDevice = "/dev/disk/by-label/swap";
  powerManagement.enable = true;

  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback exclusive_caps=1 card_label="OBS Virtual Camera"
  '';

  services.logind.settings.Login = {
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  networking = {
    extraHosts = ''
      46.101.172.11   pes6gate-ec.winning-eleven.net
      46.101.172.11   we9stun.winning-eleven.net
    '';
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
    hostName = "vin";
    networkmanager.enable = true;
    networkmanager.plugins = [
      pkgs.networkmanager-openvpn
    ];
    # nameservers = [ "1.1.1.1" "8.8.8.8" ];
  };

  services = {
    postgresql = {
      enable = true;
      package = pkgs.postgresql_16;
      enableTCPIP = true;
      settings = {
        listen_addresses = "*";
      };
      authentication = pkgs.lib.mkOverride 10 ''
        local all  all                 trust
        host  all  all  127.0.0.1/32   trust
      '';
    };
    blueman.enable = true;
    gnome.gnome-keyring.enable = true;
    pulseaudio.enable = false;
    udisks2.enable = true;
    openssh = {
      enable = true;
      ports = [ 22 ];
      settings = {
        PasswordAuthentication = true;
      };
    };
    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
    };
    displayManager = {
      defaultSession = "hyprland";
      sddm = {
        enable = true;
        theme = "${sddm-theme}";
        extraPackages = with pkgs.kdePackages; [ qtmultimedia ];
      };
    };
    power-profiles-daemon.enable = true;
  };

  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.hyprland = {
      default = [ "hyprland" "gtk" ];
    };
  };

  programs = {
    boosteroid = {
      enable = true;
      package = inputs.boosteroid.packages.${pkgs.stdenv.hostPlatform.system}.boosteroid.overrideAttrs (_: {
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
    # The nixpkgs flake source does not include programs.sqlite.
    command-not-found.enable = false;
    dconf.enable = true;
    hyprland.enable = true;
    gamemode.enable = true;
    gamescope = {
      enable = true;
      capSysNice = true;
    };
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    nix-ld.enable = true;
  };

  hardware = {
    xone.enable = true;
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    opentabletdriver.enable = true;

    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
        };
      };
    };

    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    nvidia = {
      open = false;
      nvidiaSettings = true;

      modesetting.enable = true;

      powerManagement.enable = true;
      powerManagement.finegrained = false;

      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

      prime = {
        offload.enable = false;
        sync.enable = true;
        amdgpuBusId = "PCI:5:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };

  specialisation = {
    on-the-go.configuration = {
      system.nixos.tags = [ "on-the-go" ];
      boot.initrd.kernelModules = [ "amdgpu" ];
      services.xserver.videoDrivers = [ "amdgpu" ];

      boot.extraModprobeConfig = ''
        blacklist nouveau
        options nouveau modeset=0
      '';

      services.udev.extraRules = ''
        # Remove NVIDIA USB xHCI Host Controller devices, if present
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c0330", ATTR{power/control}="auto", ATTR{remove}="1"
        # Remove NVIDIA USB Type-C UCSI devices, if present
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c8000", ATTR{power/control}="auto", ATTR{remove}="1"
        # Remove NVIDIA Audio devices, if present
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x040300", ATTR{power/control}="auto", ATTR{remove}="1"
        # Remove NVIDIA VGA/3D controller devices
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", ATTR{power/control}="auto", ATTR{remove}="1"
      '';

      boot.blacklistedKernelModules = [
        "nouveau"
        "nvidia"
        "nvidia_drm"
        "nvidia_modeset"
      ];
    };
  };
  virtualisation.docker.enable = true;
  virtualisation.virtualbox.host.enable = true;

  nixpkgs.config.permittedInsecurePackages = [
    "dotnet-runtime-6.0.36"
    "dotnet-sdk-wrapped-6.0.428"
    "dotnet-sdk-6.0.428"
    "qtwebengine-5.15.19"
  ];

  nixpkgs.overlays = [ inputs.templ.overlays.default ];

  environment.homeBinInPath = true;
  environment.systemPackages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Java goty
    jdk
    jdk11
    jdk21
    jdk25
    maven
    gradle

    #zig
    zig

    # Go
    go

    # Development
    gcc
    cmake
    # godot
    scrcpy
    gnumake
    linuxHeaders
    android-tools
    neovim
    imagemagick
    codex
    claude-code
    netlify-cli

    # Tools
    caligula # iso image
    rclone
    cargo
    nil
    rar
    unzip
    postman
    openvpn
    ripgrep
    obsidian
    anki-bin
    tree-sitter
    texliveFull
    ghostscript
    python312Packages.pylatexenc
    nixfmt
    networkmanager-libreswan
    wg-netmanager

    # Utils
    file
    # gpu-screen-recorder-gtk

    # owasp
    # zap
    # burpsuite

    # Learning
    exercism
    python313Packages.manga-ocr


    # Erlang
    gleam
    beamPackages.elixir

    # de juguete
    nodejs
    uv
    python3
    python312Packages.pip

    # La vida

    # stremio
    proton-vpn
    parsec-bin
    discord
    discord-ptb
    tidal-hifi
    google-chrome
    pulseaudio
    pavucontrol
    unstable.heroic
    prismlauncher
    unstable.r2modman
    droidcam
    anydesk
    vesktop

    # Wine & Gaming
    wine
    winetricks

  ];

  services.tailscale = {
    enable = true;
  };

  system.autoUpgrade.enable = true;
  system.autoUpgrade.allowReboot = true;

  system.stateVersion = "23.11";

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
