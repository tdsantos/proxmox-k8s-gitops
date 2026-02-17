# 🚀 Homelab with Proxmox and Kubernetes

[![IaC Lint & Validation](https://github.com/tdsantos/proxmox-k8s-gitops/actions/workflows/lint.yml/badge.svg)](https://github.com/tdsantos/proxmox-k8s-gitops/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-v1.31-blue?logo=kubernetes)](https://kubernetes.io/)

This repository documents my journey in building a production-grade **Homelab with Proxmox and Kubernetes** from scratch. It evolves from basic manual setups to a fully automated **GitOps** and **Infrastructure-as-Code (IaC)** ecosystem.

---

## 🏗️ Architecture Overview

The project uses a hybrid cloud strategy, where GitHub Actions orchestrates local infrastructure through securely connected runners.

```mermaid
graph TD
    subgraph GitHub_Cloud [GitHub Cloud]
        A[Push Code] --> B[GitHub Actions]
        B -->|Lint & Security| C{Quality Gate}
    end

    subgraph Home_Lab [Proxmox Home Lab]
        C -->|Trigger| D[Self-hosted Runner]
        D -->|Deploy| E[Terraform]
        D -->|Configure| F[Ansible]
        
        subgraph K8s_Cluster [Kubernetes Cluster]
            E -.-> CP[Control Plane]
            E -.-> W1[Worker Node 1]
            E -.-> W2[Worker Node 2]
            F --> CP
            F --> W1
            F --> W2
            
            G[Argo CD] -->|GitOps Sync| Apps[Applications]
        end
        
        H[Prometheus/Grafana] -->|Monitor| K8s_Cluster
    end
```

---

## 🛠️ Tech Stack

| Domain | Technology |
| :--- | :--- |
| **Virtualization** | [Proxmox VE](https://www.proxmox.com/) |
| **IaC** | [Terraform](https://www.terraform.io/) |
| **Configuration** | [Ansible](https://www.ansible.com/) |
| **Orchestration** | [Kubernetes](https://kubernetes.io/) |
| **CNI** | [Calico](https://www.tigera.io/project-calico/) |
| **Dashboard** | [Portainer CE](https://www.portainer.io/) |
| **GitOps** | [Argo CD](https://argoproj.github.io/cd/) |
| **CI/CD** | [GitHub Actions](https://github.com/features/actions) |
| **Observability** | Prometheus & Grafana |

---

## 🔐 Security First (Zero-Trust Approach)

I follow industry best practices for secret management even in a home lab environment:

- **Ansible Vault**: Sensitive strings (API tokens, passwords) are encrypted using `ansible-vault` with a non-versioned `.vaultpass`.
- **GitHub Secrets**: Integration keys are stored securely in GitHub Actions, never hardcoded in workflows.
- **Git Exclusion**: `.gitignore` is strictly configured to prevent accidental leaks of `.tfstate`, `.tfvars`, or keys.

---

## 🚀 Getting Started

### Prerequisites
- A running Proxmox VE instance.
- Terraform and Ansible installed locally.
- A Cloud-init ready Ubuntu image.

### Quick Start
1. **Prepare Secrets**:
   ```bash
   # Create your vault password
   echo "your_password" > .vaultpass
   ```
2. **Infrastructure Provisioning**:
   ```bash
   terraform init
   terraform apply
   ```
3. **Cluster Configuration**:
   ```bash
   ansible-playbook -i inventory.ini cluster_setup.yml --vault-password-file .vaultpass
   ```

### 4. Accessing the Cluster
After the playbook finishes, the cluster is ready. To manage it from your local machine:

1.  **Retrieve the Kubeconfig** from the master node:
    ```bash
    mkdir -p ~/.kube
    scp -i ~/.ssh/id_proxmox_k8s ubuntu@192.168.0.32:/etc/kubernetes/admin.conf ~/.kube/proxmox-config
    ```
    *(Note: Replace `192.168.0.32` with your master node IP if different)*

2.  **Configure Access**:
    You can export the variable for the current session:
    ```bash
    export KUBECONFIG=~/.kube/proxmox-config
    kubectl get nodes
    ```

    **Pro Tip**: Add this alias to your shell configuration (`~/.zshrc` or `~/.bashrc`) to easily switch contexts:
    ```bash
    # Switch to Proxmox Cluster
    alias k-proxmox="export KUBECONFIG=~/.kube/proxmox-config; echo 'Context: PROXMOX'"
    # Switch to Default (e.g., Minikube/Docker)
    alias k-default="unset KUBECONFIG; echo 'Context: DEFAULT'"
    ```

---

## 🛤️ Evolution Roadmap

- [x] Infrastructure provisioning with Terraform.
- [x] Automated Kubernetes setup with Ansible.
- [x] Security Hardening (Ansible Vault implementation).
- [x] Cluster Dashboard (Portainer CE).
- [/] **Phase 2**: CI/CD Pipeline integration with GitHub Actions.
- [ ] **Phase 3**: GitOps deployment with Argo CD.
- [ ] **Phase 4**: Full Observability stack (kube-prometheus-stack).

---

## 👨💻 Author
**Thiago Santos** - *Actively studying and implementing modern DevOps practices.*
