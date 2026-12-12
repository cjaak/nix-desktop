{
  description = "my nix config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/release-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
            url = "github:ryantm/agenix";
            inputs.nixpkgs.follows = "nixpkgs";
    };
    recyclarr-configs = {
            url = "github:recyclarr/config-templates";
            flake = false;
    };
    nix-index-database = {
            url = "github:Mic92/nix-index-database";
            inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs.url = "github:serokell/deploy-rs";
    jovian-nixos.url = "github:Jovian-Experiments/Jovian-NixOS/6087aab8ab19bc314bbe132c6f3114a85d772375";
    hyprland.url = "github:hyprwm/Hyprland";
    hy3 = {
      url = "github:outfoxxed/hy3";
      inputs.hyprland.follows = "hyprland";
    };
    NixOS-WSL = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    claude-desktop.url = "github:poeck/claude-desktop-nix-flake";
    nerv-boot = {
      url = "git+https://codeberg.org/GuillotineMelody/nervboot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, deploy-rs, jovian-nixos, NixOS-WSL, ... }@attrs:
  let
    system = "x86_64-linux";

    # Every host goes through ./. (default.nix): ./hosts/${hostName}, ./users/${username},
    # ./modules (core always; apps/hardware/virt + ./${DE} only when DE != null).
    mkHost = { hostName, username ? "charlie", DE ? null, extraModules ? [], extraArgs ? {}, lib ? nixpkgs.lib }:
      lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit hostName username DE system;
          inputs = attrs;
        } // extraArgs // attrs;
        modules = [ ./. ] ++ extraModules;
      };

  in {
    deploy.nodes.nixos-server = {
      hostname = "192.168.178.59";
      magicRollback = false;
      profiles.system = {
        sshUser = "charlie";
        user = "root";
        sshOpts = [ "-p" "69" ];
        remoteBuild = false;
        path = deploy-rs.lib.${system}.activate.nixos self.nixosConfigurations.nixos-server;
      };
    };

    nixosConfigurations = {
      nixos-desktop = mkHost {
        hostName = "desktop";
        DE = [ "awesome" "hyprland" ];
      };
      nixos-laptop = mkHost {
        hostName = "laptop";
        DE = [ "sway" ];
      };
      nixos-server = mkHost {
        hostName = "server";
        extraArgs.vars = import ./hosts/server/vars.nix;
        extraModules = [ ./modules/homelab ./modules/agenix ];
      };
      nixos-console = mkHost {
        hostName = "console";
        lib = jovian-nixos.inputs.nixpkgs.lib;
        extraModules = [ jovian-nixos.nixosModules.default ];
      };
      winix = mkHost {
        hostName = "winix";
        username = "cwiegand";   # work machine: separate user + git identity
        extraModules = [ NixOS-WSL.nixosModules.default ./modules/wsl ];
      };
    };

    templates.default = {
      path = ./.;
      description = "charlie's nix-config";
    };
  };
}
