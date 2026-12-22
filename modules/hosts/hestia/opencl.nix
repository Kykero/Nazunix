# OpenCL on the Radeon GPU through ROCm: hashcat, run from a project flake
# through direnv, finds no device without a host runtime.
# On `hestia` only: `hestia-base` stays small.
{ ... }:
{
  den.aspects.hestia.nixos.hardware.amdgpu.opencl.enable = true;
}
