#!/usr/bin/env bash

# This version of the script sets up two (legacy) VFs per PF.
# The idea is to use the two VFs from one of the ports for the interconnection between VPP and TRex, and
# the other two VFs (from the other port) for the access to the physical network (one to TRex, one to VPP).
# By splitting the VFs across the two ports, we should be avoiding any PCIe bandwidth bottlenecks.

# Reload the ice driver to ensure that both ports are visible
rmmod irdma
rmmod ice
# modprobe ice
insmod /home/miolad/ice-2.6.6/src/ice.ko

# Create vfs
echo 2 > /sys/class/net/ens1np0/device/sriov_numvfs
echo 2 > /sys/class/net/enp44s0np0/device/sriov_numvfs

# Sleep for a few seconds to ensure the VFs are created before proceeding
sleep 5

# Set MAC addresses (make sure they never change)
ip l set ens1np0 vf 0 mac aa:34:07:cc:b4:88
ip l set ens1np0 vf 1 mac 8e:c8:6f:cd:19:39
ip l set enp44s0np0 vf 0 mac 1a:16:ed:6f:2e:ee
ip l set enp44s0np0 vf 1 mac 6e:19:99:47:f1:0b
ip l set ens1np0 vf 0 trust on
ip l set ens1np0 vf 1 trust on
ip l set enp44s0np0 vf 0 trust on
ip l set enp44s0np0 vf 1 trust on

# Bring up the PFs
ip link set ens1np0 up
ip link set enp44s0np0 up

# Bind the trex VFs to vfio-pci (since trex doesn't seem to do that automatically)
modprobe vfio-pci
python3 /opt/trex/v3.08/dpdk_nic_bind.py -u 0000:2c:01.0 0000:2a:01.0
python3 /opt/trex/v3.08/dpdk_nic_bind.py -b vfio-pci 0000:2c:01.0 0000:2a:01.0
