{ den, ... }:
{
  # shared hardware aspect for the desktop.
  # disko.nix (and later hardware.nix) write into yamori-hw.
  # zram comes with gaming (gaming._.memory), on the full entity only.
  den.aspects.yamori-hw.includes = [
    den.aspects.boot-grub-efi
    den.aspects.windows-dualboot
  ];

  den.aspects.yamori.includes = [
    den.aspects.yamori-hw
    den.aspects.gaming
    den.aspects.neovim-tex
  ];
  den.aspects.yamori-base.includes = [ den.aspects.yamori-hw ];
}
