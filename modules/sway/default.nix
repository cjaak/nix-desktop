{ config, lib, pkgs, username, ... }:
let
  cfg = config.my.sway;
  swayConfig =
    builtins.replaceStrings [ "set $mod Mod4" ] [ "set $mod ${cfg.mod}" ] (builtins.readFile ./config)
    + lib.optionalString cfg.hardware.enable (builtins.readFile ./hardware.conf)
    + lib.optionalString (cfg.extraConfig != "") ("\n" + cfg.extraConfig);
in {
  options.my.sway = {
    mod = lib.mkOption {
      type = lib.types.str;
      default = "Mod4";
      description = "Modifier for all bindings (Mod4 = Super, Mod1 = Alt).";
    };
    hardware.enable = lib.mkEnableOption "touchpad, brightness keys, idle lock, nm/bluetooth applets" // { default = true; };
    loginManager.enable = lib.mkEnableOption "greetd + tuigreet starting sway" // { default = true; };
    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Appended to the sway config.";
    };
  };

  config = {
  services.greetd = lib.mkIf cfg.loginManager.enable {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
      user = "greeter";
    };
  };

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      swaylock
      swayidle
      swaybg
    ];
  };

  services.gvfs.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "*";
  };

  home-manager.users.${username} = { lib, ... }: {
    gtk = {
      enable = true;
      theme = {
        name    = "gruvbox-dark";
        package = pkgs.gruvbox-dark-gtk;
      };
      iconTheme = {
        name    = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
      gtk4.theme = {
        name    = "gruvbox-dark";
        package = pkgs.gruvbox-dark-gtk;
      };
    };
    home.pointerCursor = {
      enable  = true;
      name    = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size    = 24;
      gtk.enable = true;
    };

    xdg.configFile."sway/config".text = swayConfig;
    xdg.configFile."waybar/config.jsonc".source = ./waybar/config.jsonc;
    xdg.configFile."waybar/style.css".source = ./waybar/style.css;

    home.packages = with pkgs; [
      waybar
      mako               # wayland-native notifications
      rofi               # app launcher (Wayland support built-in since merge)
      grim               # screenshot
      slurp              # region select for screenshots
      wl-clipboard       # wl-copy / wl-paste
      wlr-randr          # output management
      playerctl          # media key support
    ] ++ lib.optionals cfg.hardware.enable [
      brightnessctl      # backlight control
      networkmanagerapplet
      blueman
    ];
  };
};
}
