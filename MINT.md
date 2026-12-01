# Linux Mint install

Tested nowhere yet: written for Mint 22.x (Ubuntu 24.04 base) from the scripts,
not run on a Mint machine. Expect to fix a small thing or two.

## What you need

- An AMD graphics card. The patched RADV driver is the whole point; Nvidia and
  Intel will not work.
- A recent kernel. RX 9000 cards need 6.13 or newer (Mint 22 ships 6.8: in
  Update Manager choose View > Linux kernels, or install `linux-generic-hwe-24.04`).
  RX 7000 and older are fine on 6.8.
- 16 GB RAM or more (the game wants about 12 GiB of its own), plus roughly 30 GB
  of disk for the builds and caches.
- Your own dump of the game. Nothing is included.

## Steps

```sh
git clone https://github.com/lobomfz/VIctory-xmem
cd VIctory-xmem
# copy the changed files from this package over the clone, then:
chmod +x *.sh tools/*.sh

./mint-deps.sh        # apt packages, rustup, allows user namespaces (asks for sudo)
```

Download GE-Proton (the `.tar.gz`, not the source) from
https://github.com/GloriousEggroll/proton-ge-custom/releases and unpack it so
you have `~/.local/share/Steam/compatibilitytools.d/GE-Proton<version>/files/bin/wine`.
(`mkdir -p ~/.local/share/Steam/compatibilitytools.d` first if it is missing.)
Apt's Wine 9 is too old and the repo is built around Wine 11 or Proton, so use
GE-Proton rather than `apt install wine`.

Open a new terminal, then:

```sh
./setup.sh            # long: builds Mesa, vkd3d-proton, the game binary
echo 'GAME=/path/to/your/dump' > run.conf
./run.sh shaders
./run.sh play
```

Run `./run.sh play` from your normal desktop session, not over ssh or sudo.

## What was changed for Mint

- `mint-deps.sh`: new. Installs the apt packages, sets mingw to the posix thread
  model, installs rustup, and lifts Ubuntu's AppArmor block on user namespaces.
- `env.sh`: adds Debian's `/usr/lib/llvm-*/bin` (clang-cl, lld-link, llvm-lib),
  Wine's tool directory (widl) and `~/.cargo/bin` to PATH.
- `setup.sh`: builds libdrm 2.4.133 and wayland-protocols 1.49 into `deps/sysroot`
  when the system ones are older (Mint 22's are), and links Mesa to them.
  Checks the mingw thread model and points at `mint-deps.sh` when tools are missing.
- `run.sh`: explains the user-namespace and systemd-session failures instead of
  dying silently.

## If something fails

- `unshare: write failed /proc/self/uid_map`: run
  `echo 'kernel.apparmor_restrict_unprivileged_userns=0' | sudo tee /etc/sysctl.d/60-userns.conf && sudo sysctl --system`
- `clang-cl` or `widl` still not found: `ls /usr/lib/llvm-*/bin | grep clang-cl` and
  `find /usr -name widl`; if it is somewhere else, add that folder to PATH.
- Logs for each build are in `deps/<name>.log`.
