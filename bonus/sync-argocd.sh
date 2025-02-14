#!/bin/bash

# Source environment variables
source ./env.sh

# Add GitLab repository to ArgoCD
echo "Adding GitLab repository to ArgoCD..."
argocd repo add $GITLAB_REPO_URL \
  --username $GITLAB_USERNAME \
  --password $GITLAB_ACCESS_TOKEN \
  --insecure-skip-server-verification

# Deploy ArgoCD Application
echo "Deploying ArgoCD application..."
cat <<EOF > application.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: $APP_NAME
  namespace: $ARGO_NAMESPACE
spec:
  project: default
  source:
    repoURL: $GITLAB_REPO_URL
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

kubectl apply -f application.yaml

echo "ArgoCD application deployed and synced successfully!"