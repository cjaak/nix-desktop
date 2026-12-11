{ config, hostName, username, system, deploy-rs, agenix, ... }: {
  imports = [
    ./hardware-configuration.nix
  ];

  boot.kernelParams = [
    "usbcore.autosuspend=-1"
    # Aerox 9 Wireless dongle disconnects ~90s after boot if not constantly polled;
    # 0x0040 = HID_QUIRK_ALWAYS_POLL keeps host traffic going so the dongle stays awake
    "usbhid.quirks=0x1038:0x185a:0x0040"
  ];

  system.stateVersion = "25.11";

  boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];

  programs.nix-ld.enable = true;

  my.rgb.enable = true;
  my.apps.workstation.enable = true;
  my.apps.swtor.enable = true;

  environment.systemPackages = [
    deploy-rs.packages.${system}.default
    agenix.packages.${system}.default
  ];

  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = hostName;
        "security" = "user";
        "map to guest" = "Bad User";
        "guest account" = "nobody";
      };
      share = {
        "path" = "/home/${username}/Share";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "yes";
        "create mask" = "0664";
        "directory mask" = "0775";
        "force user" = username;
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  systemd.tmpfiles.rules = [
    "d /home/${username}/Share 0775 ${username} users -"
  ];
}
