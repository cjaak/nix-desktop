# GUI terminal emulators. CLI tooling and the nerd font are in modules/core/terminal.
{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.ghostty ];

  home-manager.sharedModules = [
    (import ./kitty)
    (import ./wezterm)
  ];
}
