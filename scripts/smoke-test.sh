#!/bin/sh
set -eu
P=$(cd "$1" && pwd)
ROOT=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

"$P/bin/yosys" -V
"$P/bin/nextpnr-ecp5" --version

"$P/bin/yosys" -q -p "
  read_verilog $ROOT/test/dsp.v
  synth_ecp5 -top top
  select -assert-count 1 t:PRADD18A
  select -assert-count 2 t:MULT18X18D
  select -assert-count 1 t:ALU54B
  write_json $T/dsp.json"
"$P/bin/nextpnr-ecp5" -q --25k --package CABGA381 --json "$T/dsp.json" --textcfg "$T/dsp.config"
"$P/bin/ecppack" "$T/dsp.config" "$T/dsp.bit"
test -s "$T/dsp.bit"
echo "smoke test passed"
