# Google Chrome beside Zen, which stays the default browser (desktop/browser.nix).
# Unfree, covered by the global allowUnfree (modules/nix/unfree.nix).
# On `ruri` only: `ruri-base` stays small.
{ ... }:
{
  den.aspects.ruri.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.google-chrome ];
    };
}
