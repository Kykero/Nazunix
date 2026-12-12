# Memory safety net for every machine that games. Some games leak native
# memory under Proton (R.E.P.O. reached 23GB in 85 minutes on yamori).
# With no swap the kernel then evicts the page cache and thrashes: the
# desktop freezes for minutes, or locks up, before the OOM killer acts.
# - zram gives compressed swap, so RAM fills gradually instead.
# - MGLRU min_ttl_ms: when the working set of the last second can no longer
#   stay in RAM, the kernel OOM killer runs at once instead of thrashing.
#   It kills the single largest process (the leaking game), not a whole
#   terminal or session; systemd-oomd is left at its defaults.
# Hooked into gaming._.steam, which every gaming host includes.
{ den, ... }:
{
  den.aspects.gaming.provides.memory = {
    includes = [ den.aspects.zram ];
    nixos.systemd.tmpfiles.rules = [
      "w /sys/kernel/mm/lru_gen/min_ttl_ms - - - - 1000"
    ];
  };

  den.aspects.gaming.provides.steam.includes = [ den.aspects.gaming._.memory ];
}
