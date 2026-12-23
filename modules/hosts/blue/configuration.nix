{ self, inputs, ... }: {

  flake.nixosConfigurations.blue = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.blue
    ];
  };

  # Identity only. Everything machine-agnostic lives in `base`; everything
  # optional lives in the feature module that owns it.
  flake.nixosModules.blue = { pkgs, ... }: {
    imports = [
      self.nixosModules.blueHardware
      self.nixosModules.base
      self.nixosModules.desktop
      self.nixosModules.apps
      self.nixosModules.dev
      self.nixosModules.printing
      self.nixosModules.gaming
      self.nixosModules.vm
      self.nixosModules.emacs
      self.nixosModules.llms
    ];

    networking.hostName = "blue";

    services.xserver.xkb = {
      layout = "us";
    };

    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
        branch = "legacy_580";
        open = false;               # Pascal wird von den Open-Modulen NICHT unterstützt
        modesetting.enable = true;  # Pflicht für Wayland, sauberes Booten
        powerManagement.enable = true; # VRAM beim Suspend sichern → kein kaputtes Bild nach Standby
        nvidiaSettings = true;      # GUI-Tool nvidia-settings
      };

    boot.kernelPackages = pkgs.linuxPackages_latest;

    hardware.cpu.intel.updateMicrocode = true;
    hardware.enableRedistributableFirmware = true;

    hardware.graphics.extraPackages = with pkgs; [ nvidia-vaapi-driver ];
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # The onboard ALC887 (ASUS Prime Z270-P) reports its analog jacks as
    # unplugged even with speakers connected. WirePlumber then treats the
    # analog profile as unavailable and falls back to S/PDIF at every boot.
    # Turning off jack detection for this codec leaves the analog outputs
    # always usable. The [codec] line matches only this chip, so the
    # NVIDIA HDMI card is untouched.
    hardware.firmware = [
      (pkgs.writeTextDir "lib/firmware/alc887-no-jack-detect.fw" ''
        [codec]
        0x10ec0887 0x104386c7 0

        [hint]
        jack_detect = no
      '')
    ];
    boot.extraModprobeConfig = ''
      options snd-hda-intel patch=alc887-no-jack-detect.fw,alc887-no-jack-detect.fw
    '';

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "26.05"; # Did you read the comment?
  };
}
