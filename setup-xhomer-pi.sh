#!/bin/sh
# Build Xhomer (DEC Professional 350 emulator) on Raspberry Pi OS / ARM64 Linux
# and set up P/OS 3.2 and Venix 2.0 disk images.
set -eu

DEST="${1:-$HOME/xhomer-pro}"
HERE="$(cd "$(dirname "$0")" && pwd)"

for cmd in git gcc make gzip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing: $cmd"
        echo "Install with: sudo apt update && sudo apt install -y git build-essential libx11-dev"
        exit 1
    fi
done
if [ ! -f /usr/include/X11/Xlib.h ]; then
    echo "Missing X11 headers. Install with:"
    echo "  sudo apt update && sudo apt install -y libx11-dev"
    exit 1
fi

if [ ! -d "$DEST/src/.git" ]; then
    # Yan's fork of CeRiAl/Xhomer, with modern-GCC fixes already committed:
    #  -fno-common: single definition of pro_gfx_current_driver
    #  GCC 15 / C23: pin -std=gnu17 (unprototyped declarations)
    git clone https://github.com/akirayan/Xhomer.git "$DEST/src"
fi
cd "$DEST/src"
find src -name '*.o' -delete
make USE_CURSES=N USE_SDL=N USE_X=Y

mkdir -p "$DEST/disks"
cp xhomer "$DEST/xhomer"
for img in pos32 venix2; do
    if [ ! -f "$DEST/disks/$img.rd" ]; then
        gzip -dc "$HERE/$img.rd.gz" > "$DEST/disks/$img.rd"
    fi
done
# RT-11 V5.3 (Mentec hobbyist license; see pdp11_license.txt in the tarball)
if [ ! -f "$DEST/disks/rt11v53.rd" ]; then
    tar xzf "$HERE/rt11v53.rd.tgz" -C "$DEST/disks" 2>/dev/null || \
        tar xzf "$HERE/rt11v53.rd.tgz" -C "$DEST/disks"
fi

cat > "$DEST/disks/xhomer.cfg" <<'EOF'
gfx_driver = x11
rd0 = pos32.rd
EOF
cat > "$DEST/run-pos.sh" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")/disks"
printf 'gfx_driver = x11\nrd0 = pos32.rd\n' > xhomer.cfg
exec ../xhomer
EOF
cat > "$DEST/run-venix.sh" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")/disks"
printf 'gfx_driver = x11\nrd0 = venix2.rd\nforce_year = 99\n' > xhomer.cfg
exec ../xhomer
EOF
cat > "$DEST/run-rt11.sh" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")/disks"
printf 'gfx_driver = x11\nrd0 = rt11v53.rd\n' > xhomer.cfg
exec ../xhomer
EOF
chmod +x "$DEST/run-pos.sh" "$DEST/run-venix.sh" "$DEST/run-rt11.sh"

echo
echo "Done. Needs an X display (Pi desktop, or ssh -X from another machine)."
echo "  P/OS 3.2 : $DEST/run-pos.sh    (press Return / DO to log in)"
echo "  Venix 2.0: $DEST/run-venix.sh  (login: root or demo, no password)"
echo "  RT-11 5.3: $DEST/run-rt11.sh   (prompt is '.'; try DIR, HELP)"
echo "Exit: focus the emulator window, Ctrl-F1, choose Shutdown emulator."
