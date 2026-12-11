{ pkgs, username, ... }: {
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "audio" "video" ];
    shell = pkgs.fish;
    # used by every host that runs sshd (laptop, console, server)
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBwCrkUq76rnolIfL8eApseG7rlmxCWDlqPx2Xti/fYH chwiegand@proton.me"
    ];
  };

  home-manager.users.${username}.programs.git = {
    enable = true;
    settings.user = {
      name = username;
      email = "chwiegand@proton.me";
    };
  };
}
