{ config, pkgs, lib, ... }:
let
  starparseDesktop = pkgs.makeDesktopItem {
    name = "starparse";
    exec = "starparse";
    desktopName = "StarParse";
    comment = "SWTOR Combat Parser";
    categories = [ "Game" ];
    icon = "starparse";
  };

  starparse-src = pkgs.fetchFromGitHub {
    owner = "Sinrai";
    repo = "StarParse";
    rev = "master";
    hash = "sha256-tT4vPVrlHsttRF1DjFVIQHWDZUu1647hhGb5HpHiQ3s=";
  };

  starparse-deps = pkgs.stdenv.mkDerivation {
    name = "starparse-deps";
    src = starparse-src;
    nativeBuildInputs = [ pkgs.maven pkgs.jdk ];
    buildPhase = ''
      mvn -B dependency:go-offline -Dmaven.repo.local=$out
    '';
    dontInstall = true;
    outputHash = "sha256-qSUcaNtZbhoPp5Uf/00140tVmPIW5lIJyUiAVZ1eINY=";
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };

  starparse = pkgs.stdenv.mkDerivation {
    pname = "starparse";
    version = "1.1";
    src = starparse-src;
    nativeBuildInputs = [ pkgs.maven pkgs.jdk pkgs.makeWrapper ];
    buildPhase = ''
      cp -r ${starparse-deps} $TMPDIR/m2repo
      chmod -R u+w $TMPDIR/m2repo
      mvn -B package dependency:copy-dependencies -DskipTests \
        -DoutputDirectory=target/libs \
        -DincludeScope=runtime \
        -Dmaven.repo.local=$TMPDIR/m2repo
    '';
    installPhase = ''
      runHook preInstall
      install -Dm644 starparse-client/target/starparse-client-1.1.jar \
        $out/share/starparse/starparse.jar
      mkdir -p $out/share/starparse/libs
      cp starparse-client/target/libs/*.jar $out/share/starparse/libs/
      mkdir -p $out/share/starparse/javafx
      mv $out/share/starparse/libs/javafx-*.jar $out/share/starparse/javafx/
      install -Dm644 starparse-client/src/main/resources/img/Star-Wars-The-Old-Republic-8-icon.png \
        $out/share/icons/hicolor/128x128/apps/starparse.png
      install -Dm644 ${starparseDesktop}/share/applications/starparse.desktop \
        $out/share/applications/starparse.desktop
      makeWrapper ${pkgs.jre}/bin/java $out/bin/starparse \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [
          pkgs.libGL pkgs.glib pkgs.gtk3
          pkgs.libx11 pkgs.libxtst pkgs.libxxf86vm
          pkgs.zlib pkgs.freetype pkgs.fontconfig
          pkgs.cairo pkgs.harfbuzz pkgs.pango pkgs.gdk-pixbuf
          pkgs.alsa-lib pkgs.at-spi2-core pkgs.ffmpeg
        ]}" \
        --add-flags "--module-path $out/share/starparse/javafx" \
        --add-flags "--add-modules javafx.controls,javafx.fxml,javafx.graphics,javafx.media" \
        --add-flags "-cp $out/share/starparse/starparse.jar:$out/share/starparse/libs/*" \
        --add-flags "com.ixale.starparse.gui.Main"
      runHook postInstall
    '';
  };

  baras =
    let
      appimage = pkgs.appimageTools.wrapType2 {
        pname = "baras";
        version = "2026.9.30";
        src = pkgs.fetchurl {
          url = "https://github.com/baras-app/baras/releases/download/v2026.9.30/BARAS_2026.9.30_amd64.AppImage";
          hash = "sha256-vLUMuoOpekfA1UfwkMN/DccKBuMnPZoODx5y++w9AR4=";
        };
        extraInstallCommands =
          let
            icon = pkgs.fetchurl {
              url = "https://raw.githubusercontent.com/baras-app/baras/master/app/src-tauri/icons/128x128.png";
              hash = "sha256-dl2+oXYY650AA9oI/5bYUpOYp2iJ3jIkGD8BQjAy/WY=";
            };
            desktop = pkgs.makeDesktopItem {
              name = "baras";
              exec = "baras";
              desktopName = "BARAS";
              comment = "SWTOR Combat Parser";
              categories = [ "Game" ];
              icon = "baras";
            };
          in
          ''
            install -Dm644 ${desktop}/share/applications/baras.desktop $out/share/applications/baras.desktop
            install -Dm644 ${icon} $out/share/icons/hicolor/128x128/apps/baras.png
          '';
      };
    in pkgs.symlinkJoin {
      name = "baras";
      paths = [ appimage ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/baras \
          --set WEBKIT_DISABLE_DMABUF_RENDERER 1
      '';
    };
in {
  options.my.apps.swtor.enable = lib.mkEnableOption "SWTOR combat parsers (StarParse, BARAS)";

  config = lib.mkIf config.my.apps.swtor.enable {
    environment.systemPackages = [ starparse baras ];
  };
}
