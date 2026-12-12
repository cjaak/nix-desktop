{ config, pkgs, lib, username, ... }: {
  imports = [
    ./hardware-configuration.nix
  ];

  system.stateVersion = "26.11";

  programs.nix-ld.enable = true;

  # Windows is on nvme1n1 (its own drive + ESP). nerv-boot can only chainload from
  # the same ESP it was loaded from (nvme0n1p1 = /boot), so the Windows bootloader
  # is copied once: sudo mount /dev/nvme1n1p1 /mnt && sudo cp -r /mnt/EFI/Microsoft /boot/EFI/
  # Windows rarely updates bootmgfw.efi, so this stays fresh.
  boot.loader.nerv.entries = [
    { title = "WINDOWS"; subtitle = "11"; path = ''\EFI\Microsoft\Boot\bootmgfw.efi''; }
  ];

  # NVIDIA PRIME — Intel drives the display, NVIDIA available for offload.
  # modules/hardware/nvidia sets the base driver config; we only add PRIME here.
  # After install, run `lspci | grep -E 'VGA|3D'` and fill in the correct bus IDs.
  # Format: "PCI:bus:device:function" (decimal, as printed by lspci without leading zeros).
  hardware.nvidia.prime = {
    offload = {
      enable = true;
      # Adds a `nvidia-offload` convenience wrapper to system packages.
      # Usage: nvidia-offload steam, nvidia-offload <game>
      enableOffloadCmd = true;
    };
    # TODO: verify these after install with `lspci | grep -E 'VGA|3D'`
    intelBusId  = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };

  # Power management
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  # Lid switch: suspend rather than nothing (default is ignore in some configs)
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "lock";
  };

  services.openssh.enable = true;
}