#!/bin/bash

# eth0 is enp44s0np0. This interface is l2 xconnected to one of the trex memifs (memif0/1).
# eth1 is ens1np0
# memif0/0 is the "input" from trex. We get clear-text packets from this and route to wg (when testing dec)
# memif0/1 is the "output" to trex. This interface is xconnected to eth0, and it will get return traffic back to trex

V=/home/miolad/wg-testing-framework/vpp/build-root/install-vpp-native/vpp/bin/vppctl

# VFs
$V set int state eth0 up
$V set int state eth1 up
# $V set int ip address eth0 10.0.3.2/24
$V set int ip address eth1 10.0.0.7/24

# memifs
$V create interface memif id 0 master
$V create interface memif id 1 master
$V set int state memif0/0 up
$V set int state memif0/1 up
$V set int l2 xconnect memif0/1 eth0
$V set int l2 xconnect eth0 memif0/1
$V set int mac address memif0/0 02:00:00:00:00:01
$V set int ip address memif0/0 10.0.3.2/24

# WG
$V wireguard create listen-port 51820 private-key gBiCZX/Z49VU2m/pzOrYy3biH5HSa6vP3MZZyHR6pXw= src 10.0.0.7
$V set int state wg0 up
$V set int ip address wg0 10.0.1.7/24
$V wireguard peer add wg0 public-key baFCYhmvGEHlSQzBZixwkut2o/N++5LzdCnt3W6t3nU= endpoint 10.0.0.3 allowed-ip 10.0.1.0/24 allowed-ip 10.0.4.0/24 dst-port 51820
$V ip route add 10.0.1.3/32 via 10.0.1.7 wg0
$V ip route add 10.0.4.1/32 via 10.0.1.7 wg0
$V ip route add 10.0.4.2/32 via 10.0.3.1 memif0/0
$V set wireguard async mode on
