{ claude-desktop, system, hostName, lib, ... }:
let
  claudeDesktopPkg = claude-desktop.packages.${system}.default;
  isDesktop = hostName == "desktop";
in {
  imports = [ ./gaming ];

  services.mullvad-vpn.enable = true;

  home-manager.sharedModules = [
    (import ./discord)
    (import ./firefox)
    (import ./jetbrains)
    (import ./libreoffice)
    (import ./opencode)
    (import ./vscodium)
    ({ pkgs, ... }: {
      home.packages = with pkgs; [ mullvad-vpn google-chrome claudeDesktopPkg uv python314 pinta ]
        ++ lib.optionals isDesktop [ bambu-studio freecad ];
      programs.zathura.enable = true;
    })
  ] ++ lib.optionals isDesktop [
    (import ./obs)
    (import ./onlyoffice)
    (import ./blender)
  ];
}
