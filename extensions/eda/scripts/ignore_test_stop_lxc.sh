#!/bin/bash
# Quick test script to stop an LXC container to trigger the monitor alert
# Usage: ./test_stop_lxc.sh <LXC_ID>

LXC_ID=${1:-"134"}  # Default to LXC 134 if not specified
HOST="${PROXMOX_HOST:-10.35.10.10:8006}"
NODE="${PROXMOX_NODE:-lcspveh01}"
USER="${PROXMOX_USER:-aap26-ocp0-eda@pve}"
TOKEN_ID="${PROXMOX_TOKEN_ID:-eda-proxmox}"
TOKEN_SECRET="${PROXMOX_TOKEN_SECRET:-deb75753-0fd4-4d51-9acd-9d08025177bd}"

echo "Stopping LXC container ${LXC_ID} on ${NODE}..."
curl -k -X POST \
  "https://${HOST}/api2/json/nodes/${NODE}/lxc/${LXC_ID}/status/stop" \
  -H "Authorization: PVEAPIToken=${USER}!${TOKEN_ID}=${TOKEN_SECRET}"

echo -e "\nLXC ${LXC_ID} stop command sent. Monitor should detect the transition on next poll."

