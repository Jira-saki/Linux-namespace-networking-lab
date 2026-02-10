#!/bin/bash
# Description: Cleanup script for the networking lab
set -e

sudo ip netns del red || true
sudo ip netns del blue || true
sudo ip link del v-net-0 || true
sudo iptables -t nat -D POSTROUTING -s 192.168.15.0/24 -j MASQUERADE || true
echo "Cleanup Complete!"
#!/bin/bash
# Description: Cleanup script for the networking lab
sudo ip netns del red
sudo ip netns del blue
sudo ip link del v-net-0
sudo iptables -t nat -D POSTROUTING -s 192.168.15.0/24 -j MASQUERADE
echo "Cleanup Complete!"



#!/usr/bin/env bash
# Refactored cleanup script to mirror the setup logic
set -euo pipefail

BRIDGE=v-net-0
NS=(red blue)
SUBNET=192.168.15.0/24

run() { sudo "$@"; }

echo "Starting cleanup process..."

# 1. Remove NAT/iptables rule
echo "Removing iptables NAT rule..."
run iptables -t nat -D POSTROUTING -s "$SUBNET" -j MASQUERADE || echo "NAT rule already gone."

# 2. Delete Namespaces (This automatically removes associated veth pairs inside)
for ns in "${NS[@]}"; do
  echo "Deleting namespace: $ns..."
  run ip netns del "$ns" || echo "Namespace $ns not found."
done

# 3. Remove the Bridge
echo "Deleting bridge: $BRIDGE..."
run ip link del "$BRIDGE" || echo "Bridge $BRIDGE not found."

echo "Cleanup complete. Your system is back to its original state!"