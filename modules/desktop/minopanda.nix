# Minopanda: the web UI served on port 10000 by the tailnet node `minopanda`,
# opened as a web app in a chromeless Chromium window (--app), like Proton
# Calendar (proton.nix). The tailnet's MagicDNS suffix identifies the tailnet,
# so it never enters the repo: the wrapper reads it from the local tailscale
# daemon at launch and builds the full name, which the served certificate
# needs (the short name would fail TLS).
{ ... }:
{
  den.aspects.desktop-minopanda.provides.to-users.homeManager =
    { pkgs, lib, ... }:
    let
      minopanda = pkgs.writeShellScriptBin "minopanda" ''
        suffix=$(${lib.getExe pkgs.tailscale} status --json \
          | ${lib.getExe pkgs.jq} -r '.MagicDNSSuffix // empty')
        if [ -z "$suffix" ]; then
          echo "minopanda: tailscale is not connected, no MagicDNS suffix" >&2
          exit 1
        fi
        exec ${lib.getExe pkgs.chromium} \
          --user-data-dir="''${XDG_DATA_HOME:-$HOME/.local/share}/minopanda-webapp" \
          --app="https://minopanda.$suffix:10000/" "$@"
      '';
    in
    {
      home.packages = [ minopanda ];

      xdg.desktopEntries.minopanda = {
        name = "Minopanda";
        genericName = "Web app";
        exec = "minopanda";
        icon = "applications-internet";
        categories = [ "Network" ];
      };
    };
}
