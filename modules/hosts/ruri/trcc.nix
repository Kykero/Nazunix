# Thermalright Trofeo Vision: the cooler's LCD panel is driven by TRCC Linux
# (upstream flake). Its module brings the package, the udev rules that hand
# the panel to the user at the seat, the sg kernel module and the trccd user
# service that keeps the panel running from login.
# On `ruri` only: `ruri-base` stays small.
{ inputs, ... }:
{
  den.aspects.ruri.nixos = {
    imports = [ inputs.trcc-linux.nixosModules.default ];
    programs.trcc-linux.enable = true;
  };
}
