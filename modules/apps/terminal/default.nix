# GUI terminal emulators + the font they use. CLI tooling is in modules/core/terminal.
{ pkgs, ... }: {
  imports = [ ./fonts ];

  environment.systemPackages = [ pkgs.ghostty ];

  home-manager.sharedModules = [
    (import ./kitty)
    (import ./wezterm)
  ];
}
