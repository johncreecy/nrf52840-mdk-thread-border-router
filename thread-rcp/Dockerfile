# Build environment for the OpenThread radio co-processor (RCP) image.
# The base image and both source trees are pinned to what the tested build used.
# To update one, change its digest or commit below and build again.

FROM ubuntu:24.04@sha256:541f4bc68ba6724c7bbf055e3f8e9fd1be134f690a5521a22e7904249ed82f09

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

# ot-nrf528xx at the commit that was tested. It pins OpenThread itself
# (a submodule) to fa9767c48286cbc10dd7560454ee86c4bc753ba7.
ARG OT_NRF528XX_REF=fef4d611a27f1080d1c0aff71c8227b0a08e90c1
RUN git init /src/ot-nrf528xx \
    && cd /src/ot-nrf528xx \
    && git remote add origin https://github.com/openthread/ot-nrf528xx.git \
    && git fetch --depth 1 origin ${OT_NRF528XX_REF} \
    && git checkout FETCH_HEAD \
    && git submodule update --init --recursive

# Microsoft's UF2 tools, used to turn a hex file into a .uf2 file.
ARG UF2_REF=70fdee51cf15a487526e88ada2d52346596f80af
RUN git init /src/uf2 \
    && cd /src/uf2 \
    && git remote add origin https://github.com/microsoft/uf2.git \
    && git fetch --depth 1 origin ${UF2_REF} \
    && git checkout FETCH_HEAD

COPY container-build.sh /container-build.sh
WORKDIR /src/ot-nrf528xx
ENTRYPOINT ["/bin/bash", "/container-build.sh"]
