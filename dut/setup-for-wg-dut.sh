#!/usr/bin/env bash

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 N" >&2
	exit 1
fi

if ! [[ $1 =~ ^[0-9]+$ ]]; then
	echo "N must be a non-negative integer" >&2
	exit 1
fi

count=$1

# Reload the ice driver to ensure that both ports are visible
rmmod irdma
rmmod ice
rmmod wireguard
modprobe ice
# modprobe wireguard
# insmod /home/prognose/kernels/6.11.6-wg-rps-hw/wireguard.ko
# insmod /home/miolad/ice-2.6.6/src/ice.ko

sleep 5

# Increase MSI-X vectors for the NICs
for dev in 0000:2a:00.0 0000:2c:00.0; do
  devlink dev param set pci/$dev name msix_vec_per_pf_max value 128 cmode driverinit
  devlink dev reload pci/$dev
done

# Assign addresses
echo "Setting up MAC addresses"
ip l set ens1np0    address 40:a6:b7:c7:c9:48
ip l set enp44s0np0 address 40:a6:b7:c7:c9:4c

echo "Setting up IP addresses"
ip a add 10.0.2.3/24 dev enp44s0np0
for ((i=0; i<count; i++)); do
    ip a add 10.${i}.0.3/24 dev ens1np0
done

# Bring up the PFs
echo "Bringing up PFs"
ip link set ens1np0 up
ip link set enp44s0np0 up

rmmod irdma
ethtool -L ens1np0 combined 48
ethtool -L enp44s0np0 combined 48

# Wireguard
echo "Setting up Wireguard interfaces"
for ((i=0; i<count; i++)); do
    wg-quick up wg${i}
    # ip r add 10.${i}.1.0/24 dev wg${i} # Redundant because it's a connected route and added automatically, even with Table=off
done

ecmp_nexthops=()
for ((i=0; i<count; i++)); do
	ecmp_nexthops+=(nexthop via 10.${i}.1.7 dev wg${i} weight 1)
done
ip r add 10.0.4.0/24 "${ecmp_nexthops[@]}"
ip r add 10.0.4.1/32 via 10.0.2.7 dev enp44s0np0

# Static ARP
ip neigh add 10.0.2.7 lladdr aa:34:07:cc:b4:00 nud permanent dev enp44s0np0
for ((i=0; i<count; i++)); do
    ip neigh add 10.${i}.0.7 lladdr aa:34:07:cc:b4:$(printf "%02x" $((i+1))) nud permanent dev ens1np0
done

# Miscellaneous sysctls
sysctl -w net.ipv4.ip_forward=1
sysctl -w net.ipv4.fib_multipath_hash_policy=1
