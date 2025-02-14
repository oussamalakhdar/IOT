#!/bin/bash

# Source environment variables
source ./env.sh

# Install GitLab
echo "Installing GitLab..."
helm repo add gitlab https://charts.gitlab.io/
helm repo update

# Create GitLab values file
cat <<EOF > gitlab-values.yaml
global:
  hosts:
    domain: example.com
  ingress:
    configureCertmanager: false
    tls:
      enabled: false  
    https: false
certmanager-issuer:
  email: your-email@example.com
EOF

# Install GitLab
helm install gitlab gitlab/gitlab -f gitlab-values.yaml --namespace $GITLAB_NAMESPACE --create-namespace

# Wait for GitLab to be ready
echo "Waiting for GitLab to be ready..."
kubectl wait --for=condition=available deployment/gitlab-webservice -n $GITLAB_NAMESPACE --timeout=300s

# Get GitLab root password
GITLAB_ROOT_PASSWORD=$(kubectl get secret -n $GITLAB_NAMESPACE gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d)
echo "GitLab root password: $GITLAB_ROOT_PASSWORD"

echo "GitLab installed successfully!"
