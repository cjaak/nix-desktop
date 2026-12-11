{ config, lib, username, ... }:
let cfg = config.my.virt.docker; in
lib.mkIf cfg.enable (lib.mkMerge [
  (lib.mkIf cfg.rootless {
    virtualisation.docker.rootless = {
      enable = true;
      setSocketVariable = true;   # sets DOCKER_HOST for your user
    };
  })
  (lib.mkIf (!cfg.rootless) {
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
    };
    users.users.${username}.extraGroups = [ "docker" ];
  })
])
