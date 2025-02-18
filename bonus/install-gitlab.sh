#!/bin/bash

# Source environment variables
source ./env.sh

if [ -f env.sh ]; then
  source ./env.sh
else
  echo "env.sh file not found. Please ensure it's present in the directory."
  exit 1
fi

# Install GitLab
echo "Installing GitLab..."
helm repo add gitlab https://charts.gitlab.io/
helm repo update

# Create GitLab values file
cat <<EOF > gitlab-values.yaml
global:
  hosts:
    domain: mygitlab.com
    tls:
      enabled: false  
    https: false
  ingress:
    configureCertmanager: false
certmanager-issuer:
  email: olakhdar@mygitlab.com
EOF

# Install GitLab
helm install gitlab gitlab/gitlab -f gitlab-values.yaml --namespace $GITLAB_NAMESPACE --create-namespace

# Wait for GitLab to be ready
echo "Waiting for GitLab to be ready..."
kubectl wait --for=condition=available deployment/gitlab-webservice -n $GITLAB_NAMESPACE --timeout=300s

# Get GitLab root password
GITLAB_ROOT_PASSWORD=$(kubectl get secret -n $GITLAB_NAMESPACE gitlab-gitlab-initial-root-password -o jsonpath='{.data.password}' | base64 -d)
echo "GitLab root password: $GITLAB_ROOT_PASSWORD"

# Get GitLab service IP (ClusterIP)
GITLAB_SERVICE_IP=$(kubectl get service gitlab-webservice-default -n $GITLAB_NAMESPACE -o jsonpath='{.spec.clusterIP}')
echo "GitLab service IP: $GITLAB_SERVICE_IP"

# Replace GITLAB_ROOT_PASSWORD and GITLAB_SERVICE_IP in env.sh (if they exist with export)
if grep -q "^export GITLAB_PASSWORD=" env.sh; then
  sed -i "s/^export GITLAB_PASSWORD=.*/export GITLAB_PASSWORD=\"$GITLAB_ROOT_PASSWORD\"/" env.sh
else
  echo "export GITLAB_PASSWORD=\"$GITLAB_ROOT_PASSWORD\"" >> env.sh
fi

# Add or replace the GITLAB_SERVICE_IP in env.sh
if grep -q "^export GITLAB_SERVICE_IP=" env.sh; then
  sed -i "s/^export GITLAB_SERVICE_IP=.*/export GITLAB_SERVICE_IP=\"$GITLAB_SERVICE_IP\"/" env.sh
else
  echo "export GITLAB_SERVICE_IP=\"$GITLAB_SERVICE_IP\"" >> env.sh
fi


echo "GitLab installed successfully!"
