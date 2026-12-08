# Darin, asistente personal: Ollama con CUDA y avisos que arrancan con la sesión.
# Antes de activar los servicios ejecuta ./instalar.sh en el proyecto.
{ pkgs, lib, ... }:

let
  app = "\"$HOME/.local/share/asistente/app/*\"";
  java = "${pkgs.jdk25}/bin/java --enable-native-access=ALL-UNNAMED";
  # JavaFX (de Maven, lo copia instalar.sh) necesita estas librerías del sistema.
  libsVentana = lib.makeLibraryPath (with pkgs; [
    gtk3 glib libGL libx11 libxtst libxxf86vm pango cairo gdk-pixbuf atk freetype fontconfig
  ]);
  # Entrada del lanzador de aplicaciones.
  acceso = pkgs.makeDesktopItem {
    name = "darin";
    desktopName = "Darin";
    exec = "darin app";
    icon = "darin"; # ~/.local/share/icons/hicolor/512x512/apps/darin.png
  };
  # hypridle propio, aparte del tuyo: solo marca si llevas 5 minutos sin tocar nada.
  inactividad = pkgs.writeText "asistente-hypridle.conf" ''
    general {
      inhibit_sleep = 0
    }
    listener {
      timeout = 300
      on-timeout = touch "$XDG_RUNTIME_DIR/asistente-inactivo"
      on-resume = rm -f "$XDG_RUNTIME_DIR/asistente-inactivo"
      ignore_inhibit = true
    }
  '';
in
{
  environment.systemPackages = [
    pkgs.ollama-cuda
    acceso
    # Comando `darin` disponible desde cualquier terminal.
    (pkgs.writeShellScriptBin "darin" ''
      export LD_LIBRARY_PATH=${libsVentana}
      # para cambiar de idioma con fcitx5 dentro de la ventana
      export GTK_IM_MODULE=fcitx GTK_PATH=/run/current-system/sw/lib/gtk-3.0
      exec ${java} --enable-native-access=javafx.graphics \
        --module-path "$HOME/.local/share/asistente/app/javafx" --add-modules javafx.controls \
        -Dasistente.fuentes=${pkgs.noto-fonts-cjk-sans-static}/share/fonts/opentype/noto-cjk \
        -cp ${app} asistente.Main "$@"
    '')
  ];

  # Servicio de usuario (no del sistema) para reutilizar el modelo de ~/.ollama.
  systemd.user.services.ollama = {
    description = "Ollama para el asistente";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.ollama-cuda}/bin/ollama serve";
      Restart = "on-failure";
      RestartSec = "10s";
    };
  };

  systemd.user.services.darin-vigilar = {
    description = "Avisos de Darin";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    # /run/current-system/sw aporta hyprctl en la misma versión que Hyprland
    path = [ pkgs.libnotify "/run/current-system/sw" ];
    serviceConfig = {
      ExecStart = "${java} -cp %h/.local/share/asistente/app/* asistente.Main vigilar";
      Restart = "on-failure";
      RestartSec = "10s";
    };
  };

  systemd.user.services.darin-inactividad = {
    description = "Detección de inactividad de Darin";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    path = [ pkgs.coreutils pkgs.bash ];
    serviceConfig = {
      ExecStartPre = "${pkgs.coreutils}/bin/rm -f %t/asistente-inactivo";
      ExecStart = "${pkgs.hypridle}/bin/hypridle -c ${inactividad}";
      Restart = "on-failure";
      RestartSec = "10s";
    };
  };
}
