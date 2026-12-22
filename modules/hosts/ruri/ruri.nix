{ den, ... }:
{
  # shared hardware aspect for the AMD desktop (Ryzen 7 9800X3D, Radeon RX 9070 XT).
  # filesystems.nix and hardware.nix write into ruri-hw.
  # zram comes with gaming (gaming._.memory), on the full entity only.
  den.aspects.ruri-hw.includes = [
    den.aspects.boot-grub-efi
    den.aspects.windows-dualboot
  ];

  den.aspects.ruri.includes = [
    den.aspects.ruri-hw
    den.aspects.gaming
    den.aspects.neovim-tex
  ];
  den.aspects.ruri-base.includes = [ den.aspects.ruri-hw ];
}
