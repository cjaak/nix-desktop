# GUI terminal emulators. CLI tooling and the nerd font are in modules/core/cli.
{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.ghostty ];

  home-manager.sharedModules = [
    (import ./kitty)
    (import ./wezterm)
  ];
}
