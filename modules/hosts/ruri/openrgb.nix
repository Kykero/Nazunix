# RGB lighting: OpenRGB drives the board's ARGB headers, the DDR5 sticks and
# the graphics card. Its module brings the package, the udev rules, the i2c
# modules and the SDK server. The cooler's LCD panel is TRCC's (trcc.nix).
# On `ruri` only: `ruri-base` stays small.
{
  den.aspects.ruri.nixos.services.hardware.openrgb = {
    enable = true;
    # Saved from the GUI into /var/lib/OpenRGB/profiles. The RAM cannot store
    # a colour itself, so the server applies it at every boot.
    startupProfile = "White";
  };
}
