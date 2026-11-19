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
# modprobe ice
insmod /home/miolad/ice-2.6.6/src/ice.ko

# Create vfs
echo $((count + 2)) > /sys/class/net/ens1np0/device/sriov_numvfs
echo $((count + 2)) > /sys/class/net/enp44s0np0/device/sriov_numvfs

# Sleep for a few seconds to ensure the VFs are created before proceeding
sleep 5

# Set MAC addresses (make sure they never change)
for ((i=0; i<count+1; i++)); do
    mac_hex=$(printf "%02x" $i)
    ip l set ens1np0    vf $i mac aa:34:07:cc:b4:$mac_hex
    ip l set enp44s0np0 vf $i mac 1a:16:ed:6f:2e:$mac_hex

    ip l set ens1np0    vf $i trust on spoofchk off
    ip l set enp44s0np0 vf $i trust on spoofchk off
done

# These ports are for the custom DPDK decryption fast-path
ip l set ens1np0    vf $((count + 1)) mac aa:34:07:cc:b4:ff
ip l set enp44s0np0 vf $((count + 1)) mac 1a:16:ed:6f:2e:ff
ip l set ens1np0    vf $((count + 1)) trust on spoofchk off
ip l set enp44s0np0 vf $((count + 1)) trust on spoofchk off

# Bring up the PFs
ip link set ens1np0 up
ip link set enp44s0np0 up

# Bind the trex VFs to vfio-pci (since trex doesn't seem to do that automatically)
modprobe vfio-pci
python3 /opt/trex/v3.08/dpdk_nic_bind.py -u 0000:2c:01.0 0000:2a:01.0
python3 /opt/trex/v3.08/dpdk_nic_bind.py -b vfio-pci 0000:2c:01.0 0000:2a:01.0
