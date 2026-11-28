#!/bin/sh
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
B=${BUILD_DIR:-$ROOT/build}
J=${JOBS:-$(nproc)}
DEVICES=${ECP5_DEVICES:-25k;45k;85k}
NAME=ecp5dsp-linux-x64
P=$B/$NAME
HOST=$B/trellis-host

test -f "$ROOT/prjtrellis/database/devices.json" || { echo "run scripts/fetch.sh first" >&2; exit 1; }
rm -rf "$P"
mkdir -p "$P"

cmake -S "$ROOT/prjtrellis/libtrellis" -B "$B/trellis-host-build" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOST"
cmake --build "$B/trellis-host-build" -j"$J"
cmake --install "$B/trellis-host-build"

cmake -S "$ROOT/prjtrellis/libtrellis" -B "$B/trellis-build" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$P" \
  -DSTATIC_BUILD=ON -DBUILD_PYTHON=OFF -DBUILD_SHARED=OFF
cmake --build "$B/trellis-build" -j"$J"
cmake --install "$B/trellis-build"

cmake -S "$ROOT/nextpnr" -B "$B/nextpnr-build" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$P" \
  -DARCH=ecp5 -DECP5_DEVICES="$DEVICES" -DTRELLIS_INSTALL_PREFIX="$HOST" \
  -DBUILD_PYTHON=OFF -DBUILD_GUI=OFF -DSTATIC_BUILD=ON
cmake --build "$B/nextpnr-build" -j"$J"
cmake --install "$B/nextpnr-build"

cmake -S "$ROOT/yosys" -B "$B/yosys-build" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$P" \
  -DBUILD_SHARED_LIBS=OFF -DCMAKE_EXE_LINKER_FLAGS=-static \
  -DYOSYS_WITHOUT_TCL=ON -DYOSYS_WITHOUT_READLINE=ON -DYOSYS_ENABLE_UNIT_TESTS=OFF
cmake --build "$B/yosys-build" -j"$J"
cmake --install "$B/yosys-build"

mkdir -p "$P/share/licenses"
cp "$ROOT/yosys/COPYING" "$P/share/licenses/yosys.txt"
cp "$ROOT/nextpnr/COPYING" "$P/share/licenses/nextpnr.txt"
cp "$ROOT/prjtrellis/COPYING" "$P/share/licenses/prjtrellis.txt"
{
  echo "ecp5dsp $(git -C "$ROOT" describe --tags --always --dirty 2>/dev/null || echo unknown)"
  for r in yosys nextpnr prjtrellis prjtrellis/database; do
    echo "$r $(git -C "$ROOT/$r" rev-parse HEAD)"
  done
} > "$P/VERSIONS"

tar -C "$B" -czf "$B/$NAME.tar.gz" "$NAME"
echo "$B/$NAME.tar.gz"
