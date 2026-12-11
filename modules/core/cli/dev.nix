# General dev tooling, opt-in per host: my.cli.dev.enable = true;
{ config, lib, pkgs, username, ... }: {
  options.my.cli.dev.enable = lib.mkEnableOption "dev tooling: direnv, fzf, bat, jq, LSPs, formatters, devcontainer CLI";

  config = lib.mkIf config.my.cli.dev.enable {
  home-manager.users.${username} = {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    programs.fzf.enable = true;
    programs.bat.enable = true;

    home.packages = with pkgs; [
      fd
      jq
      just
      httpie
      mkcert
      devcontainer

      # language servers / formatters / linters
      nil
      alejandra
      statix
      deadnix
      shellcheck
      shfmt
      prettier
      yaml-language-server
      vscode-langservers-extracted
    ];
  };
  };
}
