# Unfree packages are allowed everywhere, no per-package allowlist.
# home-manager shares this nixpkgs (useGlobalPkgs, defaults.nix).
# The CLI ignores the system's nixpkgs.config: `nix-shell -p` reads the user's
# config.nix instead, and so do flake commands, but only with --impure.
{ ... }:
{
  den.default.nixos.nixpkgs.config.allowUnfree = true;

  den.default.homeManager.xdg.configFile."nixpkgs/config.nix".text = ''
    { allowUnfree = true; }
  '';
}
