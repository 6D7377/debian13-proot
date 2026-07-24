#!/bin/sh

set -eu

ROOTFS_URL="https://github.com/6D7377/debian13-proot/raw/refs/heads/main/debian13-rootfs.tar.xz"
PROOT_URL="https://proot.gitlab.io/proot/bin/proot"

if [ -d debian13-rootfs ]; then
    echo "❌ Debian 13 is already installed."
    echo "Directory: $(pwd)/debian13-rootfs"
    exit 1
fi

echo
echo "========================================="
echo " Debian 13 PRoot Installer"
echo "========================================="
echo

echo "[1/5] Downloading PRoot..."
curl -# -fL -o proot "$PROOT_URL"
chmod +x proot

echo
echo "[2/5] Downloading Debian 13 rootfs..."
curl -# -fL -o debian13-rootfs.tar.xz "$ROOTFS_URL"

echo
echo "[3/5] Extracting rootfs..."
mkdir -p debian13-rootfs
tar -xJf debian13-rootfs.tar.xz -C debian13-rootfs >/dev/null 2>&1

echo "[4/5] Cleaning up..."
rm -f debian13-rootfs.tar.xz

echo "[5/5] Creating launcher..."

cat > start-debian.sh << 'EOF'
#!/bin/sh

exec ./proot \
    -0 \
    -r debian13-rootfs \
    -b /dev \
    -b /proc \
    -b /sys \
    -b /tmp \
    -b /etc/resolv.conf \
    -w /root \
    /usr/bin/env -i \
        HOME=/root \
        USER=root \
        LOGNAME=root \
        HOSTNAME=debian13 \
        SHELL=/bin/bash \
        PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
        TERM="${TERM:-xterm-256color}" \
    /bin/bash --login
EOF

chmod +x start-debian.sh

echo
echo "========================================="
echo " ✔ Installation completed successfully!"
echo "========================================="
echo
echo "To start Debian:"
echo
echo "    ./start-debian.sh"
echo