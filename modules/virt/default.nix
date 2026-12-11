{ DE ? null, lib, ... }:
let
  onWithDE = desc: lib.mkEnableOption desc // { default = DE != null; };
in {
  imports = [
    ./ddev.nix
    ./docker.nix
    ./kubernetes.nix
    ./libvirt.nix
    ./podman.nix
    ./waydroid.nix
  ];

  # Hosts with a DE get everything by default (as before); others (server, winix) opt in.
  options.my.virt = {
    ddev.enable = onWithDE "ddev (+ dnsmasq for *.ddev.site, mkcert)";
    docker = {
      enable = onWithDE "docker";
      rootless = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Rootless docker. Set false for a system daemon + docker group (IDE/devcontainer friendly).";
      };
    };
    kubernetes.enable = onWithDE "local kubernetes via kind (+ kubectl, helm, k9s); pulls in docker";
    libvirt.enable = onWithDE "libvirt/qemu + virt-manager";
    podman.enable = onWithDE "podman";
    waydroid.enable = onWithDE "waydroid";
  };
}
