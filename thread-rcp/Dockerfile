# Build environment for the OpenThread radio co-processor (RCP) image.
# This only sets up the tools and fetches the source. Which tree and flash
# layout we build is still being worked out, see ../README.md.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        gcc-arm-none-eabi \
        git \
        libnewlib-arm-none-eabi \
        libstdc++-arm-none-eabi-newlib \
        ninja-build \
        python3 \
        unzip \
    && rm -rf /var/lib/apt/lists/*

# The ref is not pinned yet. Pin it to a commit once a build works.
ARG OT_NRF528XX_REF=main
RUN git clone --recurse-submodules --depth 1 --branch ${OT_NRF528XX_REF} \
        https://github.com/openthread/ot-nrf528xx.git /src/ot-nrf528xx

# Microsoft's UF2 tools, used to turn a hex file into a .uf2 file.
RUN git clone --depth 1 https://github.com/microsoft/uf2.git /src/uf2

COPY container-build.sh /container-build.sh
WORKDIR /src/ot-nrf528xx
ENTRYPOINT ["/bin/bash", "/container-build.sh"]
