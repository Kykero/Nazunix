# hestia shares its only disk with Windows 11, so NixOS was installed by
# hand into the space Windows left unallocated (docs/install.md, "Next to
# Windows on one disk"), not through disko: disko formats a whole disk.
# Two partitions of our own, found by filesystem label so no UUID or
# serial lands in the repo:
#   HESTIA_BOOT  1 GiB FAT32 ESP for GRUB and the kernels (Windows' own
#                100 MB ESP is too small and stays untouched)
#   hestia       btrfs with the usual @root @home @nix @log subvolumes
# den-bootstrap refuses this host: it finds no disko device line to patch
# and stops before touching any disk.
{ ... }:
{
  den.aspects.hestia-hw.nixos =
    let
      btrfs = subvol: {
        device = "/dev/disk/by-label/hestia";
        fsType = "btrfs";
        options = [
          "subvol=${subvol}"
          "compress=zstd:1"
          "noatime"
        ];
      };
    in
    {
      fileSystems = {
        "/" = btrfs "@root";
        "/home" = btrfs "@home";
        "/nix" = btrfs "@nix";
        # journald must be writable before switch-root
        "/var/log" = btrfs "@log" // { neededForBoot = true; };
        "/boot" = {
          device = "/dev/disk/by-label/HESTIA_BOOT";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };
      };
    };
}
