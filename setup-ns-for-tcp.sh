#!/usr/bin/env bash

# This script sets up two Linux netnss for the TCP tests

python3 /opt/trex/v3.08/dpdk_nic_bind.py -u 0000:2c:01.0 0000:2a:01.0
python3 /opt/trex/v3.08/dpdk_nic_bind.py -b iavf 0000:2c:01.0 0000:2a:01.0

sleep 5

ip netns add server
ip netns add client

ip l set ens1v0 netns server
ip l set enp44s0v0 netns client

ip netns exec server ip l set ens1v0 up
ip netns exec server ip l set ens1v0 mtu 1420
ip netns exec server ip a add 10.0.2.7/24 dev ens1v0
ip netns exec server ip a add 10.0.4.1/24 dev ens1v0
ip netns exec server ip neighbor add 10.0.2.3 lladdr 40:a6:b7:c7:c9:4c dev ens1v0 nud permanent
ip netns exec server ip r add 10.0.4.2 via 10.0.2.3
ip netns exec server iperf3 -sDB 10.0.4.1

ip netns exec client ip l set enp44s0v0 up
ip netns exec client ip l set enp44s0v0 mtu 1420
ip netns exec client ip a add 10.0.3.1/24 dev enp44s0v0
ip netns exec client ip a add 10.0.4.2/24 dev enp44s0v0
ip netns exec client ip neighbor add 10.0.3.2 lladdr 6e:19:99:47:f1:0b dev enp44s0v0 nud permanent
ip netns exec client ip r add 10.0.4.1 via 10.0.3.2

ip netns exec client bash

ip netns del client
ip netns del server
killall iperf3
python3 /opt/trex/v3.08/dpdk_nic_bind.py -b vfio-pci 0000:2c:01.0 0000:2a:01.0
