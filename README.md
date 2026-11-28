# ecp5dsp

For details about this project: https://github.com/ecp5dsp

## Install (from last release)

```sh
tar xf ecp5dsp-linux-x64.tar.gz
export PATH=$PWD/ecp5dsp-linux-x64/bin:$PATH
```

Careful adding this to your path, you don't want any collisions with other installs of oss-cad-suite.

## Build (from scratch).

```sh
scripts/fetch.sh
scripts/container-build.sh
```
