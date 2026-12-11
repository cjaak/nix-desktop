{ username, hostName, nixpkgs, ... }: {
  # NixOS-WSL: no bootloader, no DE. Gets core (nix, terminal, locale) + users via ./. like every host.
  wsl = {
    enable = true;
    defaultUser = username;
  };

  networking.hostName = hostName;
  nix.registry.nixpkgs.flake = nixpkgs;

  system.stateVersion = "26.11";
}
