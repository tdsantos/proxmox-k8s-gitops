#!/bin/bash

# Configuration
TEMPLATE_ID=9000
VM_NAME="ubuntu-2204-cloudinit"
IMAGE_URL="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
IMAGE_NAME="jammy-server-cloudimg-amd64.img"
STORAGE="local-lvm" # Adjust if your storage is named differently (e.g., local-zfs)

echo "--- Starting Proxmox Template Creation ---"

# 1. Download the image
if [ ! -f $IMAGE_NAME ]; then
    echo "Downloading Ubuntu 22.04 Cloud Image..."
    wget $IMAGE_URL -O $IMAGE_NAME
else
    echo "Image already exists, skipping download."
fi

# 2. Install libguestfs-tools for virt-customize (optional but recommended for qemu-guest-agent)
if ! command -v virt-customize &> /dev/null; then
    echo "Installing libguestfs-tools..."
    apt-get update && apt-get install -y libguestfs-tools
fi

# 3. Customize image: Install qemu-guest-agent (Critical for Terraform)
echo "Installing qemu-guest-agent into the image..."
virt-customize -a $IMAGE_NAME --install qemu-guest-agent

# 4. Create the VM
echo "Creating VM ID $TEMPLATE_ID..."
qm destroy $TEMPLATE_ID 2>/dev/null || true # Cleanup if exists
qm create $TEMPLATE_ID --name $VM_NAME --memory 2048 --cores 2 --net0 virtio,bridge=vmbr0

# 5. Import the disk
echo "Importing disk..."
qm importdisk $TEMPLATE_ID $IMAGE_NAME $STORAGE

# 6. Configure VM hardware options
echo "Configuring hardware..."
qm set $TEMPLATE_ID --scsihw virtio-scsi-pci --scsi0 $STORAGE:vm-$TEMPLATE_ID-disk-0
qm set $TEMPLATE_ID --boot c --bootdisk scsi0
qm set $TEMPLATE_ID --ide2 $STORAGE:cloudinit
qm set $TEMPLATE_ID --serial0 socket --vga serial0

# 7. Convert to template
echo "Converting to template..."
qm template $TEMPLATE_ID

echo "--- Done! Template '$VM_NAME' ($TEMPLATE_ID) created successfully. ---"
