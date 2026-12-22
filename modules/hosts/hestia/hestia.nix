{ den, ... }:
{
  # shared hardware aspect for the AMD desktop (Ryzen 7 9800X3D, Radeon RX 9070 XT).
  # filesystems.nix and hardware.nix write into hestia-hw.
  # zram comes with gaming (gaming._.memory), on the full entity only.
  den.aspects.hestia-hw.includes = [
    den.aspects.boot-grub-efi
    den.aspects.windows-dualboot
  ];

  den.aspects.hestia.includes = [
    den.aspects.hestia-hw
    den.aspects.gaming
    den.aspects.neovim-tex
  ];
  den.aspects.hestia-base.includes = [ den.aspects.hestia-hw ];
}
