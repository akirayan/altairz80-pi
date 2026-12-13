#!/bin/sh
# AltairZ80 (Peter Schorn / SIMH) + CP/M 2.2 setup for ARM64 Linux / x86_64 / macOS
# Usage: sh setup-altairz80.sh [DEST]   (default: ~/altairz80)
# Low-memory hosts (e.g. iSH on iPhone): OPT=-O0 sh setup-altairz80.sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DEST=${1:-"$HOME/altairz80"}

for cmd in gcc unzip; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "missing: $cmd" >&2
        echo "Pi/Debian: sudo apt install -y build-essential unzip" >&2
        echo "macOS:     xcode-select --install" >&2
        exit 1
    }
done

mkdir -p "$DEST/src" "$DEST/disks"
unzip -oq "$HERE/altairz80source.zip" -d "$DEST/src"

# Build without libpcre / readline development headers:
# upstream makefile_linux defines HAVE_PCRE_H/HAVE_READLINE and links
# -lpcre -lreadline; both are optional features, so strip them.
cd "$DEST/src"
sed -e 's/-DHAVE_READLINE//g' -e 's/-DHAVE_PCRE_H//g' \
    -e 's/-lreadline//g' -e 's/-lpcre//g' \
    makefile_linux > makefile_local
# Compile one file at a time (gcc -c per source) instead of upstream's
# single all-files invocation: progress is visible and peak memory is
# far lower, which matters on iSH.
cat >> makefile_local <<'MAKEEOF'

OBJ = $(SRC:.c=.o)
altairz80_objs: $(OBJ)
	$(GCC) $(OBJ) -lrt -ldl -o altairz80
%.o: %.c $(HDR)
	$(GCC) $(OPT) -D_GNU_SOURCE -DHAVE_GLOB -c $< -o $@
MAKEEOF
if [ "$(uname -s)" = "Darwin" ]; then
    # -lrt does not exist on macOS
    sed -i '' -e 's/-lrt//g' makefile_local
fi
make -f makefile_local altairz80_objs OPT="${OPT:--O3}"

# CP/M 2.2 disks (only if not already present, so a used disk survives)
for f in cpm2 cpm2.dsk app.dsk i.dsk appleiicpm.dsk; do
    [ -f "$DEST/disks/$f" ] || cp "$HERE/disks/$f" "$DEST/disks/$f"
done

cat > "$DEST/run-cpm.sh" <<EOF
#!/bin/sh
cd "$DEST/disks" && exec "$DEST/src/altairz80" cpm2
EOF
chmod +x "$DEST/run-cpm.sh"

echo
echo "Done."
echo "  CP/M 2.2: $DEST/run-cpm.sh"
echo "  Drives: A:=cpm2.dsk  B:=app.dsk  I:=i.dsk (8MB HD)  J:=appleiicpm.dsk"
echo "  Exit: type HALT at the CP/M prompt, then QUIT at sim>"
echo "  Reset disks: delete $DEST/disks/*.dsk and re-run this script."
