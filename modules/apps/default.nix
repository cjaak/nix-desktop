{ config, pkgs, claude-desktop, nixpkgs-unstable, system, lib, ... }:
let
  claudeDesktopPkg = claude-desktop.packages.${system}.default;
  cfg = config.my.apps;
in {
  imports = [
    ./gaming
    ./terminal
  ];

  options.my.apps.workstation.enable = lib.mkEnableOption
    "heavier apps for the main workstation (obs, onlyoffice, blender, bambu-studio, freecad)";

  config = {
    services.mullvad-vpn.enable = true;

    # moved out of core/terminal so headless hosts don't get them
    environment.systemPackages = with pkgs; [ todoist-electron vhs brightnessctl playerctl ];

    home-manager.sharedModules = [
      (import ./discord)
      (import ./firefox)
      (import ./jetbrains)
      (import ./libreoffice)
      (import ./opencode)
      (import ./vscodium)
      ({ pkgs, ... }: {
        home.packages = with pkgs; [
          mullvad-vpn google-chrome claudeDesktopPkg uv python314 pinta
        ] ++ lib.optionals cfg.workstation.enable [ bambu-studio freecad ];
        programs.zathura.enable = true;
      })
    ] ++ lib.optionals cfg.workstation.enable [
      (import ./obs)
      (import ./onlyoffice)
      (import ./blender)
    ];

    # bambu-studio from unstable, forced onto mesa/zink: it crashes on the NVIDIA GLX path under Wayland
    nixpkgs.overlays = lib.mkIf cfg.workstation.enable [
      (final: prev: {
        bambu-studio =
          let
            base = (import nixpkgs-unstable { inherit system; config.allowUnfree = true; }).bambu-studio;
          in
          prev.symlinkJoin {
            name = "bambu-studio-nvidia-wayland";
            paths = [ base ];
            nativeBuildInputs = [ prev.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/bambu-studio \
                --set __GLX_VENDOR_LIBRARY_NAME mesa \
                --set __EGL_VENDOR_LIBRARY_FILENAMES /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json \
                --set MESA_LOADER_DRIVER_OVERRIDE zink \
                --set GALLIUM_DRIVER zink
            '';
          };
      })
    ];
  };
}
