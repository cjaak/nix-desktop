{ config, pkgs, lib, username, ... }: {
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ nvidia-vaapi-driver ];
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Only when NVIDIA drives the display. With PRIME offload (laptop) the iGPU renders by default,
  # and forcing these would push every app onto the dGPU.
  home-manager.users.${username}.home.sessionVariables =
    lib.mkIf (!config.hardware.nvidia.prime.offload.enable) {
      LIBVA_DRIVER_NAME         = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      WLR_NO_HARDWARE_CURSORS   = "1";
      # GBM_BACKEND=nvidia-drm is intentionally omitted: it breaks XWayland,
      # which Proton (and therefore SWTOR) requires.
    };
}
