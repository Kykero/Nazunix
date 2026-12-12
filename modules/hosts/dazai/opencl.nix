# OpenCL on the CPU through PoCL: hashcat, run from a project flake through
# direnv, finds no device without a host runtime, and PoCL does not depend
# on ROCm supporting the laptop's GPU.
# On `dazai` only: `dazai-base` stays small.
{ ... }:
{
  den.aspects.dazai.nixos =
    { pkgs, ... }:
    {
      hardware.graphics.extraPackages = [ pkgs.pocl ];
    };
}
