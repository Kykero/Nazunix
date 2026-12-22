# Apps started from Noctalia's launcher run inside Noctalia's own scope
# (app-niri-noctalia-<pid>.scope). A scope stops by default once the OOM
# killer hits one of its processes, so an Electron app killed under memory
# pressure (WhatsApp, Teams on the 8 GB laptop) took the bar down with it.
# OOMPolicy=continue keeps the scope, and Noctalia, alive; only the app
# dies. The drop-in matches every such scope through systemd's prefix
# drop-in directories (`app-niri-noctalia-.scope.d`).
{ ... }:
{
  den.aspects.desktop-noctalia.provides.to-users.homeManager = {
    xdg.configFile."systemd/user/app-niri-noctalia-.scope.d/oom-continue.conf".text = ''
      [Scope]
      OOMPolicy=continue
    '';
  };
}
