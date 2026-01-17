#!/bin/bash
set -e

# Имя и настройки VM
VM_NAME="netology-swarm-worker0"
ZONE="ru-central1-a"
SUBNET="default-ru-central1-a"
IMAGE_FAMILY="ubuntu-2204-lts"
DISK_SIZE="5GB"
CLOUD_INIT="cloud-init-worker.yaml"

# Удаляем старую VM, если есть
read -p "Delete existing VM '$VM_NAME' if exists? (y/N): " CONFIRM
if [[ "$CONFIRM" == "y" || "$CONFIRM" == "Y" ]]; then
  yc compute instance delete --name "$VM_NAME" 2>/dev/null || true
fi

# Создаем новую VM с cloud-init
yc compute instance create \
  --name "$VM_NAME" \
  --zone "$ZONE" \
  --hostname worker0 \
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
echo "Worker VM created"
echo "SSH: ssh ubuntu@$VM_IP"
echo "======================================="

