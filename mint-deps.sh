#!/bin/bash
# Installs what setup.sh needs on Linux Mint / Ubuntu / Debian.
# Run once:  ./mint-deps.sh      (asks for your password via sudo)
set -euo pipefail

if ! command -v apt-get >/dev/null; then echo "this script is for apt-based systems"; exit 1; fi

# A broken third-party repo (e.g. an unsigned Spotify key) makes update return an
# error even though the Ubuntu/Mint lists refreshed fine, so don't stop on it.
sudo apt-get update || echo "warning: apt update had errors (see above); continuing"
sudo apt-get install -y \
  git curl unzip tar xz-utils make flex bison pkg-config ninja-build \
  python3 python3-venv python3-pip \
  clang lld llvm glslang-tools \
  gcc-mingw-w64-x86-64-posix g++-mingw-w64-x86-64-posix binutils-mingw-w64-x86-64 \
  wine64-tools \
  libdrm-dev libwayland-dev wayland-protocols libwayland-bin \
  libxcb1-dev libx11-dev libx11-xcb-dev libxrandr-dev libxshmfence-dev \
  libxcb-dri3-dev libxcb-present-dev libxcb-shm0-dev libxcb-sync-dev \
  libxcb-xfixes0-dev libxcb-randr0-dev \
  libexpat1-dev zlib1g-dev libzstd-dev libelf-dev \
  pulseaudio-utils systemd

# Ubuntu's mingw defaults to the win32 thread model; vkd3d-proton needs posix.
sudo update-alternatives --set x86_64-w64-mingw32-gcc /usr/bin/x86_64-w64-mingw32-gcc-posix || true
sudo update-alternatives --set x86_64-w64-mingw32-g++ /usr/bin/x86_64-w64-mingw32-g++-posix || true

# Rust comes from rustup, not apt: the repo pins its own toolchain.
if ! command -v rustup >/dev/null; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain none
fi

# Mint 22 / Ubuntu 24.04 block the user namespaces run.sh needs.
if [ "$(sysctl -n kernel.apparmor_restrict_unprivileged_userns 2>/dev/null || echo 0)" = 1 ]; then
  echo 'kernel.apparmor_restrict_unprivileged_userns=0' | sudo tee /etc/sysctl.d/60-userns.conf >/dev/null
  sudo sysctl --system >/dev/null
  echo "allowed unprivileged user namespaces (/etc/sysctl.d/60-userns.conf)"
fi

cat <<'EOF'

Done. Still needed: a Wine to run it with.
Apt's wine is too old for this. Download GE-Proton (a .tar.gz from
https://github.com/GloriousEggroll/proton-ge-custom/releases) and unpack it into
  ~/.local/share/Steam/compatibilitytools.d/
run.sh and setup.sh find it there on their own.

Open a new terminal (so cargo is on PATH), then:  ./setup.sh
EOF
