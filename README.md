# AltairZ80 + CP/M 2.2 package (darkstar / Raspberry Pi / macOS)

Builds Peter Schorn's AltairZ80 simulator (SIMH family) from source
and boots CP/M 2.2 from the bundled disks. Unlike RunCPM, it simulates
the Altair 8800 hardware itself and a real CP/M BIOS boots from the
disk images. Japanese version: [README_ja.md](README_ja.md)

## Contents

- `setup-altairz80.sh` — setup script
- `altairz80source.zip` — official source (https://schorn.ch/altair_2.php,
  the site version, which "includes some simplifications and bug fixes
  not present on GitHub")
- `disks/` — CP/M 2.2 disk set from the official Linux package
  - `cpm2` — SIMH command file (drive assignments)
  - `cpm2.dsk` — A: CP/M 2.2 system + tools (MBASIC, ...)
  - `app.dsk` — B: applications (Pascal, Prolog, ...)
  - `i.dsk` — I: 8 MB hard-disk image
  - `appleiicpm.dsk` — J: Apple II CP/M format demo

## Usage

```sh
# Raspberry Pi / Debian only (not needed on Slackware darkstar)
sudo apt update && sudo apt install -y build-essential unzip

sh setup-altairz80.sh
~/altairz80/run-cpm.sh
```

The `A>` prompt means CP/M 2.2 is up. Normal CP/M commands work:
`DIR`, `B:`, `STAT`, ... To exit, type `HALT` in CP/M to drop to the
SIMH `sim>` prompt, then `QUIT`.

## Build notes

The official `makefile_linux` requires libpcre and readline headers.
Both are optional features, so the setup script generates a
`makefile_local` with those defines and link flags removed and builds
with no extra packages. On macOS it also removes `-lrt`.
On low-memory hosts such as iSH on iPhone, where the single `-O3`
compile of all sources can exhaust memory, build with
`OPT=-O0 sh setup-altairz80.sh` instead.

## Verified

- x86_64 Linux (GCC 13): script run into an empty destination,
  build succeeds and CP/M 2.2 boots to `A>` (2026-12-12)
- Main sources pass a `-std=gnu2x` (C23) syntax check, so GCC 15's
  C23 default should not cause Xhomer-style breakage
- darkstar (Slackware AArch64, GCC 15.2): verified by Yan on
  2026-12-12 — builds clean under the C23 default, CP/M 2.2 boots,
  `DIR` works
- A real Raspberry Pi is not yet tested

## Resetting the disks

The disk images are writable working copies. Delete
`~/altairz80/disks/*.dsk` and re-run setup to restore them.

## License

The setup script and documentation are MIT-licensed (see `LICENSE`).
The AltairZ80 source is redistributable under Peter Schorn's
MIT-style license (in each file's header). The disk images are not
covered; see `NOTICE`.
