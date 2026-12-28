#!/usr/bin/env bash
# Starts the OpenThread border router container with the dongle as its radio.
# Run it as root, or as a user that is allowed to use docker.
#
# Settings can be changed with environment variables:
#   OTBR_ENV_FILE       the env file, default /etc/otbr/otbr-env.list
#   OTBR_DATA_DIR       where the border router keeps its data, default /var/lib/otbr
#   OTBR_RADIO_DEVICE   the dongle's serial port, default /dev/ttyACM0
#   OTBR_NAME           the container name, default otbr
#   OTBR_IMAGE          the image, default is the digest that was tested
#
# The serial port in OT_RCP_DEVICE (in the env file) must be the same one.
set -euo pipefail

env_file="${OTBR_ENV_FILE:-/etc/otbr/otbr-env.list}"
data_dir="${OTBR_DATA_DIR:-/var/lib/otbr}"
radio_device="${OTBR_RADIO_DEVICE:-/dev/ttyACM0}"
container_name="${OTBR_NAME:-otbr}"
image="${OTBR_IMAGE:-openthread/border-router@sha256:bf4c90f23032478f2fb39ff78c163e176e29b9bacea9023e2a73625e095f4371}"

if [ ! -f "$env_file" ]; then
    echo "missing $env_file, copy otbr-env.list.example there and edit it" >&2
    exit 1
fi

if [ ! -e "$radio_device" ]; then
    echo "missing $radio_device, is the dongle plugged in and flashed?" >&2
    exit 1
fi

mkdir -p "$data_dir"

docker run \
    --name "$container_name" \
    --detach \
    --network=host \
    --cap-add=NET_ADMIN \
    --device="$radio_device" \
    --device=/dev/net/tun \
    --volume="$data_dir":/data \
    --env-file="$env_file" \
    --restart=always \
    --log-opt max-size=10m \
    --log-opt max-file=3 \
    "$image"
