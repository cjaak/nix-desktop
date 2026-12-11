{ pkgs, ... }:
{
  # local kubernetes testing via kind (nodes run as rootless docker containers)
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  environment.systemPackages = with pkgs; [
    kind
    kubectl
    kubernetes-helm
    k9s
  ];
}
