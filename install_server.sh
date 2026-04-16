#!/bin/bash
# chmod +x myscript.sh to can run this file.
set -e

DISTRO_NAME=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
SCRIPT_NAME="Install Isaac Sim on $DISTRO_NAME server"
REPO_URL="https://github.com/kasmtech/KasmVNC.git"
REPO_DIR="KasmVNC"

echo "========================================"
echo " $SCRIPT_NAME"
echo "========================================"

# ── 1. Update OS & Install Dependencies ───────────────────────────────────────
echo ""
echo "1. Update OS & Install Dependencies"
apt update && apt upgrade -y

echo "  Installing required dependencies..."
apt install -y \
    libx11-dev \
    libxext-dev \
    libxdamage-dev \
    libxfixes-dev \
    libxrandr-dev \
    libxtst-dev \
    libxrender-dev \
    libxkbfile-dev \
    libjpeg-dev \
    libpng-dev \
    libssl-dev \
    libpixman-1-dev \
    libgl1-mesa-dev \
    x11proto-dev \
    libavcodec-dev \
    libavformat-dev \
    libavutil-dev \
    libswscale-dev \
    libva-dev \
    libfreetype6-dev \
    libgnutls28-dev \
    libpam0g-dev \
    pkg-config \
    libcpuid-dev \
    libfmt-dev \
    libdrm-dev \
    libtbb-dev \
    libxcursor-dev \
    libjpeg-turbo8-dev \
    libturbojpeg0-dev \
    xfce4 \
    xfce4-goodies
echo "  ✔  Dependencies installed"

# ── 2. Check & install Git ────────────────────────────────────────────────────
echo ""
echo "2. Checking Git..."

if ! command -v git &>/dev/null; then
    echo "  ⚠  Git not found. Installing..."
    apt install -y git
    GIT_INFO=$(git --version)
    echo "  ✔  Git installed: $GIT_INFO"
else
    GIT_INFO=$(git --version)
    echo "  ✔  Git already installed: $GIT_INFO"
fi

# ── 3. Clone Repo ─────────────────────────────────────────────────────────────
echo ""
echo "3. Cloning repository..."

if [ -d "$REPO_DIR" ]; then
    echo "  ⚠  Directory '$REPO_DIR' already exists. Pulling latest changes..."
    cd "$REPO_DIR"
    git pull
    cd ..
else
    git clone "$REPO_URL"
    echo "  ✔  Repository cloned successfully"
fi

cd "$REPO_DIR"

# ── 4. Build ──────────────────────────────────────────────────────────────────
echo ""
echo "4. Building KasmVNC..."

# Check & install cmake if missing
if ! command -v cmake &>/dev/null; then
    echo "  ⚠  cmake not found. Installing..."
    apt install -y cmake build-essential
    echo "  ✔  cmake installed"
fi

mkdir -p build && cd build

echo "  Running cmake..."
cmake ..

echo "  Compiling with $(nproc) cores..."
make -j$(nproc)

echo ""
echo "========================================"
echo " ✔  Build complete!"
echo "========================================"
