{ vars, ... }:
let
  dataDir = "${vars.serviceConfigRoot}/alvidaa";
in
{
  systemd.tmpfiles.rules = [
    "d ${dataDir} 0775 share share - -"
  ];

  virtualisation.oci-containers.containers.alvidaa = {
    image = "python:3-slim";
    autoStart = false;
    # Install paho-mqtt into a persistent volume dir on first run only
    cmd = [
      "sh" "-c"
      "cd /data/server && (test -d deps/paho || pip install --target deps paho-mqtt -q) && PYTHONPATH=deps python vidaa_server.py 192.168.178.85 8765"
    ];
    ports = [
      "192.168.178.59:8765:8765"
    ];
    volumes = [
      "${dataDir}:/data"
    ];
    extraOptions = [
      "-l=traefik.enable=true"
      "-l=traefik.http.routers.alvidaa.rule=Host(`alvidaa.${vars.domainName}`)"
      "-l=traefik.http.services.alvidaa.loadbalancer.server.port=8765"
    ];
  };
}