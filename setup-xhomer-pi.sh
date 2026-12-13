#!/bin/sh
# Build Xhomer (DEC Professional 350 emulator) on Raspberry Pi OS / ARM64
# Linux / macOS and set up P/OS 3.2, Venix 2.0 and RT-11 V5.3 disk images.
# Drivers built depend on what is installed:
#   SDL2   (libsdl2-dev / brew install sdl2)  - no X needed
#   curses (libncurses-dev)                   - text terminal, no X needed
#   X11    (libx11-dev)                       - needs an X display
set -eu

DEST="${1:-$HOME/xhomer-pro}"
HERE="$(cd "$(dirname "$0")" && pwd)"

for cmd in git gcc make gzip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing: $cmd"
        echo "Install with: sudo apt update && sudo apt install -y git build-essential"
        exit 1
    fi
done

USE_SDL=N; USE_CURSES=N; USE_X=N
if command -v sdl2-config >/dev/null 2>&1; then USE_SDL=Y; fi
if printf '#include <curses.h>\nint main(void){return 0;}\n' | \
   gcc -x c - -lncursesw -ltinfo -o /dev/null 2>/dev/null || \
   printf '#include <curses.h>\nint main(void){return 0;}\n' | \
   gcc -x c - -lncurses -o /dev/null 2>/dev/null; then USE_CURSES=Y; fi
if [ -f /usr/include/X11/Xlib.h ] || [ -f /opt/X11/include/X11/Xlib.h ]; then USE_X=Y; fi

if [ "$USE_SDL" = N ] && [ "$USE_CURSES" = N ] && [ "$USE_X" = N ]; then
    echo "No display driver available. Install at least one of:"
    echo "  sudo apt install -y libsdl2-dev     (SDL2, recommended)"
    echo "  sudo apt install -y libncurses-dev  (curses, text terminal)"
    echo "  sudo apt install -y libx11-dev      (X11)"
    echo "On macOS: brew install sdl2"
    exit 1
fi
echo "Drivers: SDL2=$USE_SDL curses=$USE_CURSES X11=$USE_X"

# Default driver for the run scripts: curses first (works locally
# and over plain ssh alike), then SDL2, then X11.
# Override per run: ./run-pos.sh sdl
if [ "$USE_CURSES" = Y ]; then DRIVER=curses
elif [ "$USE_SDL" = Y ]; then DRIVER=sdl
else DRIVER=x11; fi
# P/OS is a graphics/menu system: default it to SDL when available.
if [ "$USE_SDL" = Y ]; then POS_DRIVER=sdl; else POS_DRIVER=$DRIVER; fi

if [ ! -d "$DEST/src/.git" ]; then
    # Yan's fork of CeRiAl/Xhomer: modern-GCC fixes, zero warnings,
    # prototypes (C23-ready), SDL2 and curses drivers.
    git clone https://github.com/akirayan/Xhomer.git "$DEST/src"
else
    git -C "$DEST/src" pull --ff-only || true
fi
cd "$DEST/src"
find src -name '*.o' -delete
make USE_CURSES=$USE_CURSES USE_SDL=$USE_SDL USE_X=$USE_X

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

# Run scripts take an optional driver argument: sdl | x11 | curses
for spec in "run-pos.sh pos32.rd" "run-venix.sh venix2.rd" "run-rt11.sh rt11v53.rd"; do
    set -- $spec
    extra=""
    drv=$DRIVER
    if [ "$1" = "run-venix.sh" ]; then extra="force_year = 99\\n"; fi
    if [ "$1" = "run-pos.sh" ]; then drv=$POS_DRIVER; fi
    cat > "$DEST/$1" <<EOF
#!/bin/sh
cd "\$(dirname "\$0")/disks"
printf 'gfx_driver = %s\\nrd0 = $2\\n$extra' "\${1:-$drv}" > xhomer.cfg
exec ../xhomer
EOF
    chmod +x "$DEST/$1"
done
printf 'gfx_driver = %s\nrd0 = pos32.rd\n' "$DRIVER" > "$DEST/disks/xhomer.cfg"

echo
echo "Done. Default driver: $DRIVER (P/OS: $POS_DRIVER; override: ./run-pos.sh sdl|x11|curses)"
echo "  P/OS 3.2 : $DEST/run-pos.sh    (press Return / DO to log in)"
echo "  Venix 2.0: $DEST/run-venix.sh  (login: root or demo, no password)"
echo "  RT-11 5.3: $DEST/run-rt11.sh   (prompt is '.'; try DIR, HELP)"
echo "Exit: focus the emulator window, Ctrl-F1, choose Shutdown emulator."
