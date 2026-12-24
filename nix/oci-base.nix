{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  isAarch64 = pkgs.stdenv.hostPlatform.isAarch64;
  inherit (pkgs.stdenv.hostPlatform) efiArch;
in
{
  imports = [
    "${modulesPath}/virtualisation/oci-common.nix"
    "${modulesPath}/image/repart.nix"
  ];

  # Build a reproducible GPT + ESP + ext4 image purely in userspace (no KVM required).
  image.repart = {
    enable = true;
    name = "nixos-oci";
    partitions = {
      "10-esp" = {
        contents = {
          "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source =
            "${config.systemd.package}/lib/systemd/boot/efi/systemd-boot${efiArch}.efi";
          "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
            "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
        };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          Label = "ESP";
          # At least 512M ensures a spec-compliant FAT32 ESP for strict UEFI firmware (e.g. OCI Ampere A1 EDK2).
          SizeMinBytes = "512M";
        };
      };

      "20-root" = {
        storePaths = [ config.system.build.toplevel ];
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Label = "nixos";
          Minimize = "guess";
          GrowFileSystem = true;
        };
      };
    };
  };

  # Serial console for OCI Console Connection.
  boot.kernelParams = lib.mkAfter [
    (if isAarch64 then "console=ttyAMA0,115200n8" else "console=ttyS0,115200n8")
  ];

  # Expand root partition automatically on first boot to fill the OCI boot volume.
  boot.growPartition = true;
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
