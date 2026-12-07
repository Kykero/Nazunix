# Microsoft Teams through teams-for-linux, the Electron wrapper around the
# Teams web app packaged in nixpkgs (GPL, no unfree needed). It runs as a
# native Wayland client thanks to NIXOS_OZONE_WL (niri.nix), with PipeWire
# screen sharing through the gnome portal.
#
# multiAccount keeps several signed-in accounts in one window: the switcher
# sits at the bottom left, Ctrl+Alt+1..5 jump to the pinned ones. Accounts are
# added from the Profiles menu and stay in the app's own state. Upstream still
# calls the feature experimental.
#
# The setting goes to /etc because the app writes its own choices (theme, ...)
# to ~/.config/teams-for-linux/config.json, which a Home Manager link would
# make read-only. It merges both files, the user's one winning.
{ ... }:
{
  den.aspects.desktop-teams = {
    nixos.environment.etc."teams-for-linux/config.json".text = builtins.toJSON {
      multiAccount.enabled = true;
    };

    provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.teams-for-linux ];
      };
  };
}
