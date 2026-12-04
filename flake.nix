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
    claude-desktop.url = "github:poeck/claude-desktop-nix-flake";
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, deploy-rs, jovian-nixos, ... }@attrs:
  let
    system = "x86_64-linux";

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
        nixos-desktop = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            username = "charlie";
            hostName = "desktop";
            DE = [ "awesome" "hyprland" ];
            inputs = attrs;
           inherit system;
           } //attrs;
          modules = [./.];
       };
       nixos-server = nixpkgs.lib.nixosSystem {
         inherit system;
         specialArgs = {
           username = "charlie";
           hostName = "server";
           DE = null;
           vars = import ./hosts/server/vars.nix;
           inputs = attrs;
          inherit system;
          } //attrs;
         modules = [
            ./.
            ./modules/homelab
            ./modules/agenix
         ];
      };
       nixos-laptop = nixpkgs.lib.nixosSystem {
         inherit system;
         specialArgs = {
           username = "charlie";
           hostName = "laptop";
           DE = [ "sway" ];
           inputs = attrs;
          inherit system;
          } //attrs;
         modules = [./.];
       };
       nixos-console = jovian-nixos.inputs.nixpkgs.lib.nixosSystem {
         inherit system;
         specialArgs = {
           username = "charlie";
           hostName = "console";
           DE = null;
           inherit system;
         } // attrs;
         modules = [
           ./.
           jovian-nixos.nixosModules.default
         ];
       };
    };
    templates.default = {
      path = ./.;
      description = "The default template for Eriim's nixflakes.";
    };
  };
}