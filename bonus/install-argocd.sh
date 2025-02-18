#!/bin/bash

# Source environment variables
source ./env.sh

# Install ArgoCD
echo "Installing ArgoCD..."
kubectl create namespace $ARGO_NAMESPACE
kubectl apply -n $ARGO_NAMESPACE -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for ArgoCD to be ready
echo "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available deployment/argocd-server -n $ARGO_NAMESPACE --timeout=300s

# Get ArgoCD admin password
ARGO_PASSWORD=$(kubectl -n $ARGO_NAMESPACE get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
echo "ArgoCD admin password: $ARGO_PASSWORD"

# Replace ARGO_PASSWORD in env.sh if it exists, or add it if not
echo "Updating env.sh with the ARGO_PASSWORD..."
if grep -q "^export ARGO_PASSWORD=" ./env.sh; then
    sed -i "s|^export ARGO_PASSWORD=.*|export ARGO_PASSWORD=\"$ARGO_PASSWORD\"|" ./env.sh
else
    echo "export ARGO_PASSWORD=\"$ARGO_PASSWORD\"" >> ./env.sh
fi

# Port-forward ArgoCD server (background process)
#echo "Port-forwarding ArgoCD server..."
#kubectl port-forward svc/argocd-server -n $ARGO_NAMESPACE 8080:443 &

echo "ArgoCD installed successfully!"
echo "Access ArgoCD UI at https://localhost:8080 (username: admin, password: $ARGO_PASSWORD)"
