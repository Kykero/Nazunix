# OpenCL on the Radeon GPU through ROCm: hashcat, run from a project flake
# through direnv, finds no device without a host runtime.
# On `yamori` only: `yamori-base` stays small.
{ ... }:
{
  den.aspects.yamori.nixos.hardware.amdgpu.opencl.enable = true;
}
