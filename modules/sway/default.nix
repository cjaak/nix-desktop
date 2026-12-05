{ pkgs, username, ... }: {
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --cmd sway";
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

    xdg.configFile."sway/config".source = ./config;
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
      brightnessctl      # backlight control
      playerctl          # media key support
      networkmanagerapplet
      blueman
    ];
  };
}