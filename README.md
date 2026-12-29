# Virtual Network Topologies with Open vSwitch and SDN

The same small network built in two ways: by hand with Linux network namespaces and Open vSwitch, and with Mininet controlled by an ONOS SDN controller. Connectivity and throughput are measured with `ping` and `iperf`.

Group project by [**Javeria Kaleem**](https://github.com/Javeria54) and [**Maheen Sabir**](https://github.com/Maheen-Sabir), University of Pisa.

## Topology

```
h1 (10.0.0.1) --+                                 +-- h3 (10.0.0.3)
                |-- switch 1 -- ... -- switch N --|
h2 (10.0.0.2) --+                                 +-- h4 (10.0.0.4)
```

- **Part 1 (namespaces + Open vSwitch):** 4 hosts and 2 switches
- **Part 2 (Mininet + ONOS):** 4 hosts and any number of switches in a chain, chosen with `--switches`

All hosts are in the same subnet (`10.0.0.0/24`) and the same untagged layer 2 network.

## Files

| File | Purpose |
|---|---|
| `create_topology.sh` | Creates the namespaces, veth pairs and OVS bridges, then tests with ping |
| `delete_topology.sh` | Removes everything created by the script above |
| `mininet_topology.py` | Builds the switch chain in Mininet, then runs `pingAll` and `iperf` |
| `restart_onos.sh` | Starts a new ONOS container and configures it |
| `configure_onos.sh` | Activates the ONOS apps: `openflow`, `proxyarp`, `fwd` |

## Requirements

Linux, Open vSwitch, Mininet, Docker, `iperf`, `curl` and Python 3.6 or later.

## Run

### Part 1: namespaces and Open vSwitch

```bash
sudo ./create_topology.sh
sudo ./delete_topology.sh     # clean up
```

### Part 2: Mininet and ONOS

```bash
./restart_onos.sh
sudo python3 mininet_topology.py --switches 10
```

If ONOS is not at `172.17.0.2`, set `ONOS_IP=<address>` for the shell scripts and use `--controller-ip <address>` for the Python script.

The ONOS web GUI is at `http://172.17.0.2:8181/onos/ui`. The scripts use the default ONOS login, so run them only in a local lab.

## Results

The screenshots were taken before the scripts were renamed, so they show the old file names.

### Ping between namespaces

| From host1 to | Packet loss | Average RTT (3 pings) |
|---|---|---|
| host2 (same switch) | 0% | 0.587 ms |
| host3 (other switch) | 0% | 0.860 ms |
| host4 (other switch) | 0% | 0.875 ms |

In each test the first ping was the slowest (1.6 to 2.4 ms) and the next two took about 0.1 ms or less.

![Ping between namespaces](screenshots/01-namespaces-ping.png)

### Mininet with 10 switches

`pingAll` received 11 of 12 replies. Only the first ping from h1 to h3 was lost, and the later ping from h3 to h1 worked. A likely reason is that ONOS was still installing flow rules along the 10 switches when the first packet was sent.

![Mininet with 10 switches](screenshots/02-mininet-10-switches.png)

### Topology in the ONOS GUI

ONOS detected all 10 switches and 4 hosts. It shows 18 links because each of the 9 switch-to-switch links is counted once in each direction.

![ONOS GUI](screenshots/03-onos-gui.png)

### TCP throughput

| Test | Duration | Throughput |
|---|---|---|
| h3 to h1, first run (10 switches) | 5 s | 25.3 Gbit/s |
| h3 to h1, second run | 5 s | 30.8 Gbit/s |
| h2 to h1 (same switch) | 10 s | 57.6 Gbit/s |
| h2 to h1 (same switch) | 5 s | 51.2 Gbit/s |

Throughput was higher between hosts on the same switch. The links are virtual, so these numbers depend on the CPU of the machine and not on a physical network.

![iperf results](screenshots/04-iperf.png)

## Limitations and next steps

- Each test was run only once or twice, so the numbers are indicative
- Link bandwidth and delay are not limited; Mininet `TCLink` could be used to model real links
- Possible extensions: VLAN tags, redundant paths, and link failure tests with ONOS
