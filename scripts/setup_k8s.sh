#!/bin/bash

# ==============================================================================
# Kubernetes Preparation Script (Kubeadm)
# Author: Thiago (DevOps Pro)
# Description: Automates installation of ContainerD, Kubeadm, Kubelet and dependencies.
# Compatible with: Ubuntu 22.04 LTS
# ==============================================================================

set -e # Abort script immediately if any command fails

# Log colors
GREEN='\033[0;32m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[SETUP] $1${NC}"
}

config_kernel_modules() {
    log "Loading Kernel modules (overlay, br_netfilter)..."
    cat <<EOF | sudo tee /etc/modules-load.d/containerd.conf
overlay
br_netfilter
EOF
    sudo modprobe overlay
    sudo modprobe br_netfilter
}

config_sysctl_networking() {
    log "Configuring Sysctl networking parameters (Bridge)..."
    cat <<EOF | sudo tee /etc/sysctl.d/99-kubernetes-cri.conf
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
    sudo sysctl --system
}

install_dependencies() {
    log "Installing system dependencies (curl, gnupg, conntrack)..."
    sudo apt-get update -y
    # 'conntrack' and 'socat' are essential for kubeadm
    sudo apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release conntrack socat
}

install_containerd() {
    log "Installing and Configuring ContainerD..."
    
    # 1. Configure Docker Repository (Updated ContainerD)
    sudo mkdir -p /etc/apt/keyrings
    if [ ! -f /etc/apt/keyrings/docker.gpg ]; then
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    fi
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    # 2. Install Package
    sudo apt-get update
    sudo apt-get install -y containerd.io

    # 3. Generate default configuration
    sudo mkdir -p /etc/containerd
    containerd config default | sudo tee /etc/containerd/config.toml > /dev/null
    
    # 4. Crucial adjustments in config.toml
    # Enable SystemdCgroup (Mandatory for K8s >= 1.24)
    sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
    # Set correct sandbox image
    sudo sed -i 's|sandbox_image = ".*"|sandbox_image = "registry.k8s.io/pause:3.10"|' /etc/containerd/config.toml

    sudo systemctl restart containerd
    sudo systemctl enable containerd
}

install_kube_tools() {
    log "Installing Kubeadm, Kubelet and Kubectl (v1.31)..."
    
    # Download K8s public key
    if [ ! -f /etc/apt/keyrings/kubernetes-apt-keyring.gpg ]; then
        curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
    fi

    # Add repository
    echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list

    sudo apt-get update
    sudo apt-get install -y kubelet kubeadm kubectl
    sudo apt-mark hold kubelet kubeadm kubectl # Prevents accidental automatic updates
}

# --- Main Execution ---
log "Starting Kubernetes Node Setup..."
config_kernel_modules
config_sysctl_networking
install_dependencies
install_containerd
install_kube_tools

log "Installation completed successfully! The node is ready for 'kubeadm init' or 'kubeadm join'. 🚀"
