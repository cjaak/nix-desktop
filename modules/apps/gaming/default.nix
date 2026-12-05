{ pkgs, lib, ... }:
let
  antimicrox = pkgs.antimicrox.overrideAttrs (_: {
    version = "3.6.1";
    src = pkgs.fetchFromGitHub {
      owner = "AntiMicroX";
      repo = "antimicrox";
      rev = "3.6.1";
      hash = "sha256-frPXUTbD5Wk0Wo8E9L8Es5GCvWY55Qx0RGSkYDaVs6g=";
    };
  });
in {
  imports = [ ./swtor.nix ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
  programs.gamemode.enable = true;
  services.flatpak.enable = true;
  environment.systemPackages = with pkgs; [
    gamescope
    mangohud
    antimicrox  # overridden to 3.6.1, fixes signal-handler re-entrancy crash on controller events
    lutris
    heroic
    wine
    parsec-bin
    xclicker
    prismlauncher
  ];

  home-manager.sharedModules = [
    ({ lib, ... }: {
      home.file.".config/antimicrox/standard4arrowkeys.gamecontroller.amgp".source = ./standard4arrowkeys.gamecontroller.amgp;

      home.activation.antimicroxSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        _cfg="$HOME/.config/antimicrox/antimicrox_settings.ini"
        if [ ! -f "$_cfg" ] || [ -L "$_cfg" ]; then
          rm -f "$_cfg"
          mkdir -p "$(dirname "$_cfg")"
          cat > "$_cfg" << 'EOF'
[General]
DisplayNames=0
LastProfileDir=/home/charlie/.config/antimicrox

[Controllers]
Controller03002a52de000000545700001101000022222356ConfigFile1=/home/charlie/.config/antimicrox/standard4arrowkeys.gamecontroller.amgp
Controller03002a52de000000545700001101000022222356LastSelected=/home/charlie/.config/antimicrox/standard4arrowkeys.gamecontroller.amgp
EOF
        fi
      '';
    })
  ];
}
