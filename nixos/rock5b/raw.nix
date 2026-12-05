{lib, config, pkgs, modulesPath, ...}:

{
  boot = {
    growPartition = true;
    loader.systemd-boot.enable = true;
  };

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    autoResize = true;
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/ESP";
    fsType = "vfat";
  };

  system.build.raw = import "${toString modulesPath}/../lib/make-disk-image.nix" {      
      inherit pkgs lib config; # We inherit the config.

      partitionTableType = "efi";
      format = "raw";
  };

  # formatAttr = "raw";
  # fileExtension = ".img";
}
