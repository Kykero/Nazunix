# OpenCL on the Radeon GPU through ROCm: hashcat, run from a project flake
# through direnv, finds no device without a host runtime.
# On `ruri` only: `ruri-base` stays small.
{ ... }:
{
  den.aspects.ruri.nixos.hardware.amdgpu.opencl.enable = true;
}
