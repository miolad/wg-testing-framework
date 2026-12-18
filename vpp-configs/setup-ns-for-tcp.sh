#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 N" >&2
	exit 1
fi

if ! [[ $1 =~ ^[0-9]+$ ]]; then
	echo "N must be a non-negative integer" >&2
	exit 1
fi

count=$1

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
ip netns exec server sysctl -w net.ipv4.fib_multipath_hash_policy=1

ip netns exec client ip l set enp44s0v0 up
ip netns exec client ip l set enp44s0v0 mtu 1420
for ((i=0; i<count; i++)); do
    ip netns exec client ip a add 10.${i}.3.1/24 dev enp44s0v0
    ip netns exec client ip neighbor add 10.${i}.3.2 lladdr 1a:16:ed:6f:2e:$(printf "%02x" $((i + 1))) dev enp44s0v0 nud permanent
done
ip netns exec client ip a add 10.0.4.2/24 dev enp44s0v0
ecmp_nexthops=()
for ((i=0; i<count; i++)); do
	ecmp_nexthops+=(nexthop via 10.${i}.3.2 dev enp44s0v0 weight 1)
done
ip netns exec client ip r add 10.0.4.1 "${ecmp_nexthops[@]}"
ip netns exec client sysctl -w net.ipv4.fib_multipath_hash_policy=1

ip netns exec client bash

ip netns del client
ip netns del server
killall iperf3
python3 /opt/trex/v3.08/dpdk_nic_bind.py -b vfio-pci 0000:2c:01.0 0000:2a:01.0
