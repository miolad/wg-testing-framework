#!/usr/bin/env bash

set -euo pipefail

# Generates however many VPP startup<i>.conf files for wg multi-tunnel setups

# Given a linux network interface name, returns its PCIe address
get_pcie_address() {
	local iface=$1
	ethtool -i "$iface" | grep "bus-info" | awk '{print $NF}'
}

if [[ $# -ne 1 ]]; then
	echo "Usage: $0 N" >&2
	exit 1
fi

if ! [[ $1 =~ ^[0-9]+$ ]]; then
	echo "N must be a non-negative integer" >&2
	exit 1
fi

count=$1

for ((i=0; i<count; i++)); do
  vfnum=$((i + 1))
  extint_iface="ens1v$vfnum"
  intint_iface="enp44s0v$vfnum"
  cat > "configs/startup${i}.conf" <<EOF
unix {
  #nodaemon
  log /var/log/vpp/vpp$((i+1)).log
  full-coredump
  cli-listen /run/vpp/cli$((i+1)).sock
  gid vpp
}
api-trace {
  on
}
api-segment {
  gid vpp
}
socksvr {
  socket-name /run/vpp/api$((i+1)).sock
}
statseg {
  socket-name /run/vpp/stats$((i+1)).sock
}
cpu {
  main-core $((2*i + 14))
  corelist-workers $((2*i + 14 + 1))#,$((3*i + 14 + 2))
}
dpdk {
  dev default {
    num-rx-queues 1
    num-tx-queues 1
  }
  dev $(get_pcie_address ${extint_iface}) {
    name ethext
  }
  dev $(get_pcie_address ${intint_iface}) {
    name ethint
  }
}

EOF
done
