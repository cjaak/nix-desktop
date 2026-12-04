{ claude-desktop, system, ... }:
let
  claudeDesktopPkg = claude-desktop.packages.${system}.default;
in {
  imports = [ ./gaming ];

  services.mullvad-vpn.enable = true;

  home-manager.sharedModules = [
    (import ./discord)
    (import ./firefox)
    (import ./jetbrains)
    (import ./libreoffice)
    (import ./obs)
    (import ./onlyoffice)
    (import ./opencode)
    (import ./vscodium)
    (import ./blender)
    ({ pkgs, ... }: {
      home.packages = with pkgs; [ mullvad-vpn bambu-studio google-chrome freecad claudeDesktopPkg uv python314 pinta ];
      programs.zathura.enable = true;
    })
  ];
}
