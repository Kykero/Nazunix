# Installing from a USB stick

The repo is the installer: `den-bootstrap` runs from a NixOS live USB, wipes
the chosen disk, installs the `-base` gateway and then the full profile.

## 1. Prepare the stick

Any NixOS ISO works: the **graphical** one (KDE desktop, easy Wi-Fi, open a
terminal) or the **minimal** one (console only). The graphical installer is
never used; only the terminal is. Write the ISO to a USB stick with Ventoy,
Rufus (dd mode) or `dd`.

Optional second stick (or a Ventoy data partition next to the ISO): a
`nazunix-keys/` directory. It is picked up automatically, nothing in it
enters the repo.

| File | Role |
|---|---|
| `id_ed25519`, `id_ed25519.pub` | the `nazuna` SSH key (one key, every device), registered on GitHub as authentication and signing key: pushes and signs commits |
| `ssh_host_ed25519_key`, `.pub` | optional, pre-seeded sshd host key so the machine identity is stable |
| `git.env` | optional, `GIT_NAME=…` and `GIT_EMAIL=…` (GitHub noreply address). With it, the generated host files are committed and pushed from the ISO |

`NAZUNIX_KEYS=/path` points at the directory explicitly if auto-detection
misses it.

To create the stick from a machine with `ssh-keygen` and `gh`:

```bash
mkdir nazunix-keys && cd nazunix-keys
ssh-keygen -t ed25519 -N "" -C nazuna -f id_ed25519          # no passphrase: the ISO uses it unattended
ssh-keygen -t ed25519 -N "" -C "" -f ssh_host_ed25519_key
printf 'GIT_NAME=Kykero\nGIT_EMAIL=<id>+Kykero@users.noreply.github.com\n' > git.env
gh ssh-key add id_ed25519.pub --title nazuna --type authentication
gh ssh-key add id_ed25519.pub --title nazuna --type signing   # needs the admin:ssh_signing_key scope
```

Delete `nazunix-keys/` from the stick once the machine is installed: the key
then lives in `/home/nazuna/.ssh` there.

## 2. Boot the stick

Boot from USB (F12 / firmware boot menu, Secure Boot off). Connect to the
network: the network icon on the graphical ISO, `nmtui` on the minimal one.

Keyboard: the live system is QWERTY. Switch before typing anything that
matters (the password at the end):

```bash
setxkbmap fr   # graphical ISO, in the terminal
loadkeys fr    # minimal ISO
```

## 3. Run the installer

```bash
sudo -i
nix --extra-experimental-features "nix-command flakes" run github:Kykero/Nazunix#den-bootstrap
```

It asks, in order:

1. **host**: an existing one (`dazai`, `yamori`) or "new host" plus a name
2. **user**: `nazuna`
3. **disk**: the internal disks are listed with path, size and model; the
   live USB is excluded. **The chosen disk is wiped entirely** (GPT, 1 GB
   ESP, btrfs). Dual boot only works with a second physical disk: pick the
   one without Windows, check the model and size in the list.
4. **also install the full profile right after `-base`?** answer **yes** to
   get the desktop (niri, Noctalia, greeter) in the same run. `-base` stays
   in the GRUB menu as the fallback generation.

It then generates `hardware.nix`, patches `disko.nix` with the chosen disk,
shows the diff, evaluates both toplevels **before** touching the disk, and
asks for the irreversible confirmation. Caches are passed to `nixos-install`
automatically. It ends with `passwd <user>` and never reboots by itself.

## 3b. Next to Windows on one disk (hestia)

`den-bootstrap` formats the whole disk. A machine whose only disk already
holds Windows, with unallocated space left for NixOS, is installed by hand
into that space instead. Its host declares `filesystems.nix` (partitions
found by label) rather than `disko.nix`, and `den-bootstrap` stops on it
before touching a disk. Disable Windows Fast Startup first, so the NTFS
volume is cleanly closed.

From the live ISO, as root (`sudo -i`), host `hestia` here:

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
lsblk -o NAME,SIZE,FSTYPE,LABEL,PARTLABEL     # find the disk; Windows' partitions stay as they are
DISK=/dev/nvme0n1
sgdisk -p "$DISK"                             # "Total free space" must show the unallocated space

# two new partitions in the largest free block; existing ones are not touched
sgdisk -n 0:0:+1G -t 0:EF00 -c 0:HESTIA_BOOT "$DISK"
sgdisk -n 0:0:0   -t 0:8300 -c 0:hestia      "$DISK"
partprobe "$DISK"; udevadm settle
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL "$DISK"   # check: two new partitions, Windows' still there

mkfs.vfat -F 32 -n HESTIA_BOOT /dev/disk/by-partlabel/HESTIA_BOOT
mkfs.btrfs -L hestia /dev/disk/by-partlabel/hestia
mount /dev/disk/by-label/hestia /mnt
for sv in @root @home @nix @log; do btrfs subvolume create "/mnt/$sv"; done
umount /mnt

o=compress=zstd:1,noatime
mount -o subvol=@root,$o /dev/disk/by-label/hestia /mnt
mkdir -p /mnt/{home,nix,var/log,boot}
mount -o subvol=@home,$o /dev/disk/by-label/hestia /mnt/home
mount -o subvol=@nix,$o  /dev/disk/by-label/hestia /mnt/nix
mount -o subvol=@log,$o  /dev/disk/by-label/hestia /mnt/var/log
mount -o fmask=0077,dmask=0077 /dev/disk/by-label/HESTIA_BOOT /mnt/boot

git clone https://github.com/Kykero/Nazunix /root/Nazunix
F=/root/Nazunix
subs=$(nix eval --raw "$F#nixosConfigurations.hestia.config.nix.settings.substituters" --apply 'builtins.concatStringsSep " "')
keys=$(nix eval --raw "$F#nixosConfigurations.hestia.config.nix.settings.trusted-public-keys" --apply 'builtins.concatStringsSep " "')
for h in hestia-base hestia; do
  nixos-install --root /mnt --flake "$F#$h" --no-root-passwd \
    --option extra-substituters "$subs" --option extra-trusted-public-keys "$keys"
done
nixos-enter --root /mnt -c 'passwd nazuna'
```

Then, with the `nazunix-keys/` stick mounted (path from `lsblk`), copy the
user key and the checkout:

```bash
K=/run/media/nixos/Ventoy/nazunix-keys        # adjust to where the stick is mounted
install -d -m 700 /mnt/home/nazuna/.ssh
install -m 600 "$K/id_ed25519" /mnt/home/nazuna/.ssh/
install -m 644 "$K/id_ed25519.pub" /mnt/home/nazuna/.ssh/
cp -a /root/Nazunix /mnt/home/nazuna/Nazunix
nixos-enter --root /mnt -c 'chown -R nazuna:users /home/nazuna/.ssh /home/nazuna/Nazunix'
```

After the first boot, replace the placeholder `hardware.nix` with the real
one and push it:

```bash
nixos-generate-config --no-filesystems --show-hardware-config   # keep only the boot.* / hardware.* lines
```

GRUB lists Windows through its `bootmgfw.efi` (windows-dualboot.nix). If a
Windows update puts its own boot manager first again, move GRUB back up in
the firmware boot order.

## 4. First boot

Remove the stick, reboot. The Noctalia greeter shows up; the session is
"Niri". Noctalia starts from `modules/desktop/noctalia/<host>.toml`, or
`base.toml` for a new machine; tune it from its GUI, `den-rebuild` saves it.

If the ISO could not push (no `git.env`), the checkout with the generated
host files is in `~/Nazunix`, staged:

```bash
cd ~/Nazunix && git status
git commit -m "feat(<host>): hardware and disk from den-bootstrap"
git push                            # CI evaluates the new host
```

If the full profile was not installed from the ISO (answered no, or it
failed), from the `-base` system:

```bash
nix run ~/Nazunix#den-warm          # pull the full closure from the caches
nh os switch                        # switch to <host> (full)
```

Day-2 rebuilds:

```bash
nix run ~/Nazunix#den-rebuild       # ff-only pull + nh os switch
```

What it does, its arguments and its failure modes:
[den-rebuild.md](den-rebuild.md).
