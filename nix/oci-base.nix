{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  isAarch64 = pkgs.stdenv.hostPlatform.isAarch64;
in
{
  imports = [
    "${modulesPath}/virtualisation/oci-image.nix"
  ];

  # Serial console for OCI Console Connection.
  boot.kernelParams = lib.mkAfter [
    (if isAarch64 then "console=ttyAMA0,115200n8" else "console=ttyS0,115200n8")
  ];

  # Expand root partition automatically on first boot to fill the OCI boot volume.
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    autoResize = true;
  };

  # Read SSH keys, hostname, and user-data from OCI instance metadata (169.254.169.254).
  services.cloud-init = {
    enable = true;
    network.enable = true;
    settings.datasource_list = [ "Oracle" ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # Keep memory usage comfortable on 1 GB AMD E2.1.Micro instances.
  zramSwap.enable = true;

  # Keep the base image minimal for fast import and low storage footprint.
  documentation.enable = false;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  networking.hostName = lib.mkDefault "nixos-oci";
  system.stateVersion = lib.mkDefault "26.05";
}
