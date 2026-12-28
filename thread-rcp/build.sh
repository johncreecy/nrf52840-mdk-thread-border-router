#!/usr/bin/env bash
# Builds the image and then the firmware. The results appear in ./out.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$here/out"

docker build -t mdk-thread-rcp "$here"
docker run --rm -v "$here/out:/out" mdk-thread-rcp
