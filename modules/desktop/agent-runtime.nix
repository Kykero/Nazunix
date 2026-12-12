# OmO downloads a verified desktop engine built for generic Linux. Keep
# upstream's binary and checksum checks; supply its ELF loader on NixOS.
{ ... }:
{
  den.aspects.desktop-agent-runtime.nixos =
    { pkgs, ... }:
    {
      programs.nix-ld = {
        enable = true;
        libraries = [ pkgs.stdenv.cc.cc ];
      };
    };
}
