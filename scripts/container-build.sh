#!/bin/sh
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ENGINE=${ENGINE:-$(command -v podman || command -v docker)}
IMAGE=${IMAGE:-docker.io/library/ubuntu:24.04}

exec "$ENGINE" run --rm -v "$ROOT":/src -w /src \
  -e JOBS -e ECP5_DEVICES -e DEBIAN_FRONTEND=noninteractive "$IMAGE" sh -euc '
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends \
      build-essential cmake git ca-certificates pkg-config python3 python3-dev \
      libboost-all-dev libeigen3-dev bison flex gawk zlib1g-dev libffi-dev \
      libbz2-dev liblzma-dev libzstd-dev >/dev/null
    git config --global --add safe.directory "*"
    scripts/build.sh
    scripts/smoke-test.sh build/ecp5dsp-linux-x64
  '
