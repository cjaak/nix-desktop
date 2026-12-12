# nerv-boot: Evangelion/MAGI-styled UEFI menu that chainloads into systemd-boot.
# https://codeberg.org/GuillotineMelody/nervboot
{ inputs, ... }: {
  imports = [
    ../systemd   # nerv-boot sits in front of systemd-boot; keep it enabled
    inputs.nerv-boot.nixosModules.default
  ];

  boot.loader.nerv = {
    enable = true;
    settings = {
      timeout = 5;
      bls-limit = 5;   # matches boot.loader.systemd-boot.configurationLimit in core/nix
    };
    # Plymouth splash (requires boot.initrd.systemd.enable = true)
    # plymouth.enable = true;
  };
}
