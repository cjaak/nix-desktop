{ config, lib, pkgs, ... }:
lib.mkIf config.my.virt.kubernetes.enable {
  # kind runs the cluster nodes as docker containers
  my.virt.docker.enable = true;

  environment.systemPackages = with pkgs; [
    kind
    kubectl
    kubernetes-helm
    k9s
  ];
}
