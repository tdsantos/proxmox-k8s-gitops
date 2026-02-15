# Portainer CE - Kubernetes Dashboard

Interface gráfica para gerenciamento do cluster Kubernetes.

## Pré-requisitos

1. **Local Path Provisioner** (StorageClass para bare-metal):
   ```bash
   kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.30/deploy/local-path-storage.yaml
   kubectl patch storageclass local-path -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
   ```

## Instalação

```bash
# 1. Criar namespace e PVC
kubectl apply -f namespace.yaml
kubectl apply -f pvc.yaml

# 2. Instalar Portainer CE
kubectl apply -n portainer -f https://raw.githubusercontent.com/portainer/k8s/master/deploy/manifests/portainer/portainer.yaml

# 3. Verificar
kubectl get pods -n portainer
kubectl get svc -n portainer
```

## Acesso

| Protocolo | URL |
|-----------|-----|
| HTTP | `http://<NODE_IP>:30777` |
| HTTPS | `https://<NODE_IP>:30779` |

> Na primeira vez, você será solicitado a criar um usuário **admin**.
