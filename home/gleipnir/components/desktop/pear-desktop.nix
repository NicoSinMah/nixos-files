{
  lib,
  stdenv,
  fetchFromGitHub,
  applyPatches,
  makeWrapper,
  electron,
  python3,
  copyDesktopItems,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  makeDesktopItem,
  nix-update-script,
}:
let
  version = "3.11.2";
  src = applyPatches {
    name = "pear-desktop-${version}-source";
    src = fetchFromGitHub {
      owner = "pear-devs";
      repo = "pear-desktop";
      rev = "a1102b3160544170384ddd6fbebe3485fa1b8f44";
      hash = "sha256-Jv0D6tpOGVnnL7DgyeJINdhqX2UF+yBK61doV6Qk4oE=";
    };
    patches = [
      ./pear-desktop-electron-builder.patch
      ./pear-desktop-mpris.patch
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pear-desktop";
  inherit version src;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-M20Bu8LCIBPDfcrs7bqrBdPLd9438RNR37kd2/gdhRw=";
  };

  nativeBuildInputs = [
    makeWrapper
    python3
    nodejs
    pnpmConfigHook
    pnpm_10
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [ copyDesktopItems ];

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = 1;

  postBuild =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      cp -R ${electron.dist}/Electron.app Electron.app
      chmod -R u+w Electron.app
    ''
    + ''
      pnpm build
      ./node_modules/.bin/electron-builder \
        --dir \
        -c.electronDist=${if stdenv.hostPlatform.isDarwin then "." else electron.dist} \
        -c.electronVersion=${electron.version}
    '';

  desktopItems = [
    (makeDesktopItem {
      name = "com.github.th_ch.youtube_music";
      exec = "pear-desktop %u";
      icon = "pear-desktop";
      desktopName = "Pear Desktop";
      startupWMClass = "com.github.th_ch.youtube_music";
      categories = [ "AudioVideo" ];
    })
  ];

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin}
    mv pack/mac*/YouTube\ Music.app $out/Applications
    ln -s "$out/Applications/YouTube Music.app/Contents/MacOS/YouTube Music" $out/bin/pear-desktop
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mkdir -p "$out/share/pear-desktop"
    cp -r pack/*-unpacked/{locales,resources{,.pak}} "$out/share/pear-desktop"

    install -Dm0644 assets/icon.png $out/share/icons/hicolor/512x512/apps/pear-desktop.png
  ''
  + ''
    runHook postInstall
  '';

  postFixup = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    makeWrapper ${electron}/bin/electron $out/bin/pear-desktop \
      --add-flags $out/share/pear-desktop/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --set-default ELECTRON_IS_DEV 0 \
      --inherit-argv0
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Electron wrapper around YouTube Music";
    homepage = "https://github.com/pear-devs/pear-desktop";
    changelog = "https://github.com/pear-devs/pear-desktop/blob/master/changelog.md#${
      lib.replaceStrings [ "." ] [ "" ] finalAttrs.src.tag
    }";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      aacebedo
      SuperSandro2000
    ];
    mainProgram = "pear-desktop";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
  };
})
