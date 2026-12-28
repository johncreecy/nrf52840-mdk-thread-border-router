# Running the RCP with a Thread border router

This is how the dongle was used as the radio for [OpenThread's border router](https://openthread.io/guides/border-router/docker/run) (the upstream `openthread/border-router` image, nothing custom). It was tried once, on one setup, and is not a general guide.

**Tested with:** a Raspberry Pi 4 (64-bit), Debian 13, Docker from Debian's own package (`docker.io` 26.1.5), the dongle flashed with the RCP from `../`, and the Pi on Ethernet. The agent reported Thread 1.4.0 and the RCP version of this build.

## 1. Flash the dongle

See the top-level README. The dongle should then appear on the host as a serial port, `/dev/ttyACM0`.

## 2. Host settings

The border router needs IP forwarding and router announcements on the interface that faces the LAN. These are the same lines as the setup script in OpenThread's Docker guide, with the interface set explicitly. Replace `eth0` with yours.

`/etc/sysctl.d/60-otbr-accept-ra.conf`:

```
net.ipv6.conf.eth0.accept_ra = 2
net.ipv6.conf.eth0.accept_ra_rt_info_max_plen = 64
```

`/etc/sysctl.d/60-otbr-ip-forward.conf`:

```
net.ipv6.conf.all.forwarding = 1
net.ipv4.ip_forward = 1
```

Apply them with `sudo sysctl -p` and the file names, or reboot.

## 3. Run it

```
sudo mkdir -p /etc/otbr
sudo cp otbr-env.list.example /etc/otbr/otbr-env.list
sudo nano /etc/otbr/otbr-env.list
```

Set `OT_INFRA_IF` to the LAN interface. The REST API is only reachable from this computer unless you uncomment `OT_REST_LISTEN_ADDR`, which Home Assistant on another computer needs. The API has no login, and anyone who can reach it can read or change the Thread network.

Then start it:

```
sudo ./run-otbr.sh
```

There is also a `docker-compose.yml` with the same settings, for `docker compose up -d`. It has not been tested, and it needs the `docker compose` command, which Debian's `docker.io` package does not include.

The image is pinned to the digest that was tested. To try a newer one, set `OTBR_IMAGE` for the script, or change the `image:` line in the compose file.

## 4. Check it

```
sudo docker logs otbr
sudo docker exec otbr ot-ctl state
sudo docker exec otbr ot-ctl rcp version
sudo docker exec otbr ot-ctl networkname
```

Before a network is configured, `state` says `disabled`. `rcp version` should show this build. Do not print `ot-ctl dataset active`, it contains the network key.

## 5. Joining a network

This repository does not cover forming or joining a Thread network. What worked here: Home Assistant's OpenThread Border Router integration, pointed at `http://<host>:8081` (with `OT_REST_LISTEN_ADDR` set, see step 3), configured the border router onto Home Assistant's preferred Thread network, and the border router then attached to that network (first as a child, a few minutes later as a router).

## Stopping it

```
sudo docker update --restart=no otbr
sudo docker stop otbr
```

Without the first line, the container is started again after every boot and fails when the dongle is not plugged in.
