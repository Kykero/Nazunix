# gaming

Games and their runtimes, as one den aspect `gaming` with one sub-aspect
per file under `gaming.provides`.

| File | Aspect | What it does |
| --- | --- | --- |
| `gaming.nix` | `gaming` | The full bundle: includes `steam`, `proton-ge`, `protontricks`, `prism`, `me3`, `split-lock`, `wine`, `sunshine` and `moonlight`. |
| `steam.nix` | `gaming._.steam` | `programs.steam` at the NixOS level (32-bit graphics, controller udev rules, Remote Play firewall ports). |
| `memory.nix` | `gaming._.memory` | Memory safety net, included by `steam` so every gaming host gets it: `zram`, and MGLRU `min_ttl_ms` = 1000 so the kernel OOM killer takes a leaking game instead of the desktop thrashing. |
| `proton-ge.nix` | `gaming._.proton-ge` | GE-Proton as an extra Steam compat tool, for Wine's Wayland driver (keyboard layout switching in games). |
| `protontricks.nix` | `gaming._.protontricks` | winetricks for the Wine prefixes of Proton games (`programs.steam.protontricks`). |
| `split-lock.nix` | `gaming._.split-lock` | `kernel.split_lock_mitigate = 0`, as on SteamOS: games that take split locks are no longer slowed down by the kernel. |
| `prism.nix` | `gaming._.prism` | Prism Launcher for Minecraft, in the users' `home.packages`. |
| `wine.nix` | `gaming._.wine` | wine-tkg from the nix-gaming input, in the users' `home.packages`. |
| `sunshine.nix` | `gaming._.sunshine` | Sunshine stream host (`services.sunshine`): KMS capture via `capSysAdmin`, firewall ports, Avahi discovery; configured and paired from its web UI on port 47990. |
| `moonlight.nix` | `gaming._.moonlight` | Moonlight client (`moonlight-qt`), in the users' `home.packages`. |

## Notes

- Not part of any profile; hosts include it directly
  (`modules/hosts/<machine>/<machine>.nix`). `yamori` takes the full
  `gaming` bundle, `dazai` only `gaming._.steam` (8GB RAM).
- wine-tkg comes prebuilt from the nix-gaming cache (`nix/caches.nix`).
- Steam is unfree, allowed globally by `nix/unfree.nix`.
- Sunshine is a user service started on demand
  (`systemctl --user start sunshine`), not with the session; the
  first launch asks for an admin account at `https://localhost:47990`.
- X11 games under niri rely on `desktop/niri-xwayland.nix`.
