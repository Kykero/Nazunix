# Games that take split locks (Monster Hunter Wilds traps on yamori) are
# slowed down by the kernel's split-lock mitigation, which serialises and
# sleeps the trapping thread. SteamOS ships it off; the kernel still logs
# the detection warning.
{ ... }:
{
  den.aspects.gaming.provides.split-lock.nixos.boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;
}
