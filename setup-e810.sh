#!/usr/bin/env bash

# Reload the ice driver to ensure that both ports are visible
rmmod irdma
rmmod ice
# modprobe ice
insmod /home/miolad/ice-2.6.6/src/ice.ko

# Create vfs
echo 1 > /sys/class/net/ens1np0/device/sriov_numvfs
echo 1 > /sys/class/net/enp44s0np0/device/sriov_numvfs

# Sleep for a few seconds to ensure the VFs are created before proceeding
sleep 5

# Set MAC addresses (make sure they never change)
ip l set ens1np0 vf 0 mac aa:34:07:cc:b4:88
ip l set enp44s0np0 vf 0 mac 1a:16:ed:6f:2e:ee
ip l set ens1np0 vf 0 trust on
ip l set enp44s0np0 vf 0 trust on

# Bring up the PFs
ip link set ens1np0 up
ip link set enp44s0np0 up
