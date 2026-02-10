#!/usr/bin/env bash
# Refactored, concise setup script for the lab
set -euo pipefail

BRIDGE=v-net-0
NS=(red blue)
IPS=(192.168.15.1/24 192.168.15.2/24)
GW_IP=192.168.15.5/24
GW_ADDR=192.168.15.5
SUBNET=192.168.15.0/24

run() { sudo "$@"; }

create_bridge() {
  run ip link add "$BRIDGE" type bridge || true
  run ip link set "$BRIDGE" up
}

create_namespace() {
  local ns=$1
  run ip netns add "$ns" || true
}

connect_veth() {
  local ns=$1 ip=$2
  local veth=veth-${ns}
  local vethbr=${veth}-br
  run ip link add "$veth" type veth peer name "$vethbr"
  run ip link set "$veth" netns "$ns"
  run ip link set "$vethbr" master "$BRIDGE"
  run ip -n "$ns" addr add "$ip" dev "$veth"
  run ip -n "$ns" link set "$veth" up
  run ip link set "$vethbr" up
}

enable_nat() {
  run ip addr add "$GW_IP" dev "$BRIDGE" || true
  for ns in "${NS[@]}"; do
    run ip netns exec "$ns" ip route add default via "$GW_ADDR" || true
  done
  run sysctl -w net.ipv4.ip_forward=1
  run iptables -t nat -A POSTROUTING -s "$SUBNET" -j MASQUERADE
}

main() {
  create_bridge
  for i in "${!NS[@]}"; do
    ns=${NS[$i]}
    ip=${IPS[$i]}
    create_namespace "$ns"
    connect_veth "$ns" "$ip"
  done
  enable_nat
  echo "Setup complete. Test with: sudo ip netns exec red ping 8.8.8.8"
}

main "$@"
#!/bin/bash
# Description: Automated script to setup 2 Namespaces connected via Bridge with NAT

set -e

echo "Creating Network Bridge..."
sudo ip link add v-net-0 type bridge
sudo ip link set v-net-0 up

echo "Creating Namespaces (red & blue)..."
sudo ip netns add red
sudo ip netns add blue

echo "Connecting Namespaces to Bridge via veth pairs..."
sudo ip link add veth-red type veth peer name veth-red-br
sudo ip link set veth-red netns red
sudo ip link set veth-red-br master v-net-0

sudo ip link add veth-blue type veth peer name veth-blue-br
sudo ip link set veth-blue netns blue
sudo ip link set veth-blue-br master v-net-0

echo "Configuring IP Addresses and bringing interfaces UP..."
sudo ip -n red addr add 192.168.15.1/24 dev veth-red
sudo ip -n red link set veth-red up
sudo ip link set veth-red-br up

sudo ip -n blue addr add 192.168.15.2/24 dev veth-blue
sudo ip -n blue link set veth-blue up
sudo ip link set veth-blue-br up

echo "Enabling Internet Access (NAT)..."
sudo ip addr add 192.168.15.5/24 dev v-net-0
sudo ip netns exec red ip route add default via 192.168.15.5
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -s 192.168.15.0/24 -j MASQUERADE

echo "Lab Setup Complete! Test with: sudo ip netns exec red ping 8.8.8.8"
#!/bin/bash
# Description: Automated script to setup 2 Namespaces connected via Bridge with NAT

set -e # stop on error

echo "Creating Network Bridge..."
sudo ip link add v-net-0 type bridge
sudo ip link set v-net-0 up

echo "Creating Namespaces (red & blue)..."
sudo ip netns add red
sudo ip netns add blue

echo "Connecting Namespaces to Bridge via veth pairs..."
sudo ip link add veth-red type veth peer name veth-red-br
sudo ip link set veth-red netns red
sudo ip link set veth-red-br master v-net-0

sudo ip link add veth-blue type veth peer name veth-blue-br
sudo ip link set veth-blue netns blue
sudo ip link set veth-blue-br master v-net-0

echo "Configuring IP Addresses and bringing interfaces UP..."
sudo ip -n red addr add 192.168.15.1/24 dev veth-red
sudo ip -n red link set veth-red up
sudo ip link set veth-red-br up

sudo ip -n blue addr add 192.168.15.2/24 dev veth-blue
sudo ip -n blue link set veth-blue up
sudo ip link set veth-blue-br up

echo "Enabling Internet Access (NAT)..."
sudo ip addr add 192.168.15.5/24 dev v-net-0
sudo ip netns exec red ip route add default via 192.168.15.5
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -s 192.168.15.0/24 -j MASQUERADE

echo "Lab Setup Complete! Test with: sudo ip netns exec red ping 8.8.8.8"
#!/bin/bash
# Description: Automated script to setup 2 Namespaces connected via Bridge with NAT

set -e # stop on error

echo "Creating Network Bridge..."
sudo ip link add v-net-0 type bridge
sudo ip link set v-net-0 up

echo "Creating Namespaces (red & blue)..."
sudo ip netns add red
sudo ip netns add blue

echo "Connecting Namespaces to Bridge via veth pairs..."
sudo ip link add veth-red type veth peer name veth-red-br
sudo ip link set veth-red netns red
sudo ip link set veth-red-br master v-net-0

sudo ip link add veth-blue type veth peer name veth-blue-br
sudo ip link set veth-blue netns blue
sudo ip link set veth-blue-br master v-net-0

echo "Configuring IP Addresses and bringing interfaces UP..."
sudo ip -n red addr add 192.168.15.1/24 dev veth-red
sudo ip -n red link set veth-red up
sudo ip link set veth-red-br up

sudo ip -n blue addr add 192.168.15.2/24 dev veth-blue
sudo ip -n blue link set veth-blue up
sudo ip link set veth-blue-br up

echo "Enabling Internet Access (NAT)..."
sudo ip addr add 192.168.15.5/24 dev v-net-0
sudo ip netns exec red ip route add default via 192.168.15.5
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -s 192.168.15.0/24 -j MASQUERADE

echo "Lab Setup Complete! Test with: sudo ip netns exec red ping 8.8.8.8"