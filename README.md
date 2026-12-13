# P/OS on Raspberry Pi (Xhomer, DEC Professional 350 emulator)

Created 2026-12-11. A sibling of the RunCPM package for CP/M.
Japanese version: [README_ja.md](README_ja.md)

## Contents

- `setup-xhomer-pi.sh` — setup script. It clones Xhomer itself from
  Yan's fork, https://github.com/akirayan/Xhomer
  (a fork of CeRiAl/Xhomer with two modern-GCC fixes committed:
  the `-fno-common` link fix, and pinning `-std=gnu17` in the Makefile
  for GCC 15's C23 default. Moved from bundled patches to the fork
  on 2026-12-12.)
- `pos32.rd.gz` — P/OS 3.2 hard-disk image (from the official
  xhomer.isani.org distribution, md5 a611327714417d9b629cd20e540ce974,
  expands to 67,108,864 bytes)
- `venix2.rd.gz` — Venix 2.0 hard-disk image (same source,
  md5 22d5c154c11cc762f03d609ddbce4d0b, expands to 33,554,432 bytes)
- `rt11v53.rd.tgz` — RT-11 V5.3 hard-disk image (same source,
  md5 ce604ff437514808f820f93d33639167; Mentec hobbyist license
  in `pdp11_license.txt` inside the tarball)

## Setup on Raspberry Pi

```sh
sudo apt update
sudo apt install -y git build-essential libsdl2-dev libncurses-dev libx11-dev
sh setup-xhomer-pi.sh
~/xhomer-pro/run-pos.sh
```

The setup script builds every driver whose libraries are installed:
SDL2 (no X needed; on macOS `brew install sdl2`, no XQuartz),
curses (text terminal, works over plain ssh), and X11.
The run scripts default to curses (works over ssh too), then SDL2,
then X11; run-pos.sh defaults to SDL2 when available, since P/OS
is a graphics/menu system.  They take an
optional driver argument: `./run-pos.sh sdl`.

Note: the curses driver decodes the bitmap screen back into text by
matching glyph shapes.  Text screens (P/OS, RT-11, Venix) read fine,
including over ssh, but bitmap graphics - such as the Venix `demo`
account - cannot be represented; they show as density blocks.
Use SDL2 or X11 for graphics.

- P/OS 3.2: `~/xhomer-pro/run-pos.sh` — press Return or DO at the login screen
- Venix 2.0: `~/xhomer-pro/run-venix.sh` — login `root` or `demo`, no password
  (`force_year = 99` is set to work around its Y2K bug)
- RT-11 V5.3: `~/xhomer-pro/run-rt11.sh` — KMON prompt `.`, try `DIR`, `HELP`.
  RT-11 is single-user: no login, no user areas. No Fortran compiler
  is included in the image.
- Exit: focus the emulator window, Ctrl-F1, choose "Shutdown emulator".
  If Ctrl-F1 is captured by the host (e.g. inside VMware Fusion),
  stop it from another terminal with `pkill xhomer` once back at a prompt.

The disk images are writable. If one gets corrupted, delete
`~/xhomer-pro/disks/*.rd` and re-run setup to expand pristine copies.

## Verified

- 2026-12-11, x86_64 Linux: Xhomer (HEAD 01d0c5e, 2012 code) builds with
  `make USE_CURSES=N USE_SDL=N USE_X=Y`; P/OS 3.2 reaches its V3.2 login
  screen, Venix 2.0 reaches `login:`, RT-11 V5.3 reaches the KMON prompt
  (boot-tested under Xvfb). The setup script itself was run end to end
  into an empty destination.
- ARM64 verified: 2026-12-12, Slackware AArch64 -current (GCC 15.2,
  hostname darkstar) — after the gnu17 pin it builds, and P/OS, Venix
  and RT-11 all boot. A real Raspberry Pi is not yet tested, but it is
  the same ARM64 Linux, so it should work.
- macOS would need XQuartz, and Apple clang's strictness may require
  further fixes. Unverified.

## License

The setup script and documentation are MIT-licensed (see `LICENSE`).
The disk images are not: they belong to their respective owners and are
included unmodified for preservation and personal, non-commercial use.
See `NOTICE` for provenance, md5 values, and terms.
