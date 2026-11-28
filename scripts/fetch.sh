#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

git submodule update --init yosys nextpnr prjtrellis
git -C yosys submodule update --init --recursive
git -C prjtrellis submodule init database
git -C prjtrellis config submodule.database.url https://github.com/ecp5dsp/prjtrellis-db.git
git -C prjtrellis submodule update database
