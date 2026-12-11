# Work identity (winix). Same Linux setup as charlie, separate git identity and no personal ssh key.
{ pkgs, username, ... }: {
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "audio" "video" ];
    shell = pkgs.fish;
  };

  home-manager.users.${username} = {
    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "cwiegand";
          email = "charlie.wiegand@sn-invent.de";
        };
        push = {
          default = "current";
          autoSetupRemote = true;
        };
        merge.conflictstyle = "diff3";
        diff.colorMoved = "default";
      };
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        line-numbers = true;
        side-by-side = true;
        navigate = true;
      };
    };
  };
}
