#!/bin/bash
set -e

VM_NAME="netology-swarm-manager"
ZONE="ru-central1-a"
SUBNET="default-ru-central1-a"
IMAGE_FAMILY="ubuntu-22-04-lts"
DISK_SIZE="10GB"
CLOUD_INIT="cloud-init-manager.yaml"

read -p "Delete existing VM '$VM_NAME' if exists? (y/N): " CONFIRM
if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
  yc compute instance delete --name "$VM_NAME" 2>/dev/null || true
fi

yc compute instance create \
  --name "$VM_NAME" \
  --zone "$ZONE" \
  --hostname manager1 \
  --cores 2 \
  --memory 2GB \
  --create-boot-disk size=10GB,type=network-hdd,image-family=ubuntu-2204-lts,image-folder-id=standard-images \
  --network-interface subnet-name=$SUBNET,nat-ip-version=ipv4 \
  --metadata-from-file user-data="$CLOUD_INIT"

echo
echo "Waiting 30s for VM to initialize..."
sleep 30

VM_IP=$(yc compute instance get "$VM_NAME" --format json | jq -r '.network_interfaces[0].primary_v4_address.one_to_one_nat.address')

echo "======================================="
echo "Manager VM created"
echo "SSH: ssh ubuntu@$VM_IP"
echo "======================================="

