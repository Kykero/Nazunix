# Thermalright Trofeo Vision: the cooler's LCD panel is driven by TRCC Linux
# (upstream flake). Its module brings the package, the udev rules that hand
# the panel to the user at the seat, the sg kernel module and the trccd user
# service that keeps the panel running from login.
# On `hestia` only: `hestia-base` stays small.
{ inputs, ... }:
{
  den.aspects.hestia.nixos = {
    imports = [ inputs.trcc-linux.nixosModules.default ];
    programs.trcc-linux.enable = true;
  };
}
