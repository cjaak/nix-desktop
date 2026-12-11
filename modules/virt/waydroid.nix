{ config, lib, ... }:
lib.mkIf config.my.virt.waydroid.enable {
  virtualisation.waydroid.enable = true;
}
