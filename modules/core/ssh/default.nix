{ lib, ... }: {
  # Shared sshd hardening. Hosts only decide whether it runs: services.openssh.enable = true;
  services.openssh.settings = {
    PasswordAuthentication = lib.mkDefault false;
    PermitRootLogin = lib.mkDefault "no";
  };
}
