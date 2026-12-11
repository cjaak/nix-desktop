# CLI only: this loads on every host, including headless ones.
# Terminal emulators and fonts live in modules/apps/terminal.
{ pkgs, ... }: {
  imports = [
    ./fish
  ];

  environment.systemPackages = with pkgs; [
    btop
    gh
    mods
    nitch
    ripgrep
    unzip
    zoxide
    zip
    gcc
    python3
    python3Packages.pip
    ffmpeg
    cron
    file
    wget
    openssl
    nodejs
  ];

  home-manager.sharedModules = [
    (import ./starship)
    (import ./tmux)
    (import ./nvim)
    (import ./yazi)
  ];
}
