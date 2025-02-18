#!/bin/bash

# Source environment variables
source ./env.sh

# Add GitLab repository to ArgoCD using kubectl (Accessing ArgoCD's ConfigMap or Secret)
echo "Adding GitLab repository to ArgoCD..."

kubectl -n argocd apply -f - <<EOF
apiVersion: v1
kind: Namespace
metadata:
  name: $APP_NAMESPACE
---
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: $APP_NAME
  namespace: $ARGO_NAMESPACE
spec:
  project: default
  source:
    repoURL: $GITLAB_URL_ARGO
    targetRevision: HEAD
    path: $APP_PATH
  destination:
    server: https://kubernetes.default.svc
    namespace: $APP_NAMESPACE
  syncPolicy:
    automated:
      selfHeal: true
      prune: true
EOF

# Trigger synchronization using the ArgoCD API (sync the application from Kubernetes)
echo "Syncing ArgoCD application..."
kubectl -n argocd patch application $APP_NAME --type merge -p '{"status": {"sync": {"status": "Synced"}}}'

