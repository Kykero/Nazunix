# me3 (Mod Engine 3): mod loader for FromSoftware games under Proton.
# Profiles live in ~/.config/me3/profiles; `me3 launch -p <profile> -g <game>`.
# The launcher entry starts Nightreign with the mmv-weapons profile; the
# unmodded game is still launched from Steam. me3 runs the game itself, with
# the Proton build Steam maps to it (Properties > Compatibility) and none of
# Steam's launch options. For the game to follow niri's keyboard layout that
# build must be GE-Proton: the entry points me3 at the Nix-provided one, which
# Steam only exposes inside its own FHS environment, and turns on Wine's
# Wayland driver (see proton-ge.nix). Both variables are inert on Valve Proton.
#
# The entry also forces Proton's builtin MSVC runtime. Steam's vcredist install
# script drops an old native msvcp140 (14.28) into the game prefix, which the
# prefix prefers; mod natives built with MSVC 14.40+ (custom_drop_fxrs.dll)
# then crash in DllMain, me3 aborts its deferred attach (LoadLibraryExW, os
# error 998) and the game runs half-modded: no savefile redirect, no oversized
# regulation fix, "failed to save game". Proton's builtins are current.
{ ... }:
{
  den.aspects.gaming.provides.me3.provides.to-users.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = [ pkgs.me3 ];

      xdg.desktopEntries.nightreign-modded = {
        name = "ELDEN RING NIGHTREIGN (modded)";
        comment = "Nightreign with the mmv-weapons me3 profile";
        exec = lib.concatStringsSep " " [
          (lib.getExe' pkgs.coreutils "env")
          "PROTON_ENABLE_WAYLAND=1"
          "WINEDLLOVERRIDES=msvcp140,msvcp140_1,vcruntime140,vcruntime140_1,concrt140=b"
          "STEAM_EXTRA_COMPAT_TOOLS_PATHS=${pkgs.proton-ge-bin.steamcompattool}"
          (lib.getExe' pkgs.me3 "me3")
          "launch -p mmv-weapons -g nightreign"
        ];
        # Icon installed by Steam's own desktop shortcut for the game.
        icon = "steam_icon_2622380";
        categories = [ "Game" ];
        terminal = false;
      };
    };
}
