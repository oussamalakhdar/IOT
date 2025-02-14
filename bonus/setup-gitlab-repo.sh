#!/bin/bash

# Source environment variables
source ./env.sh

# Clone the repository (if it exists)
echo "Cloning GitLab repository..."
git clone $GITLAB_REPO_URL /tmp/argocd-apps

# Create manifest directory
mkdir -p /tmp/argocd-apps/$APP_PATH

# Add sample manifests
cat <<EOF > /tmp/argocd-apps/$APP_PATH/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP_NAME
spec:
  replicas: 3
  selector:
    matchLabels:
      app: $APP_NAME
  template:
    metadata:
      labels:
        app: $APP_NAME
    spec:
      containers:
      - name: nginx
        image: nginx:latest
        ports:
        - containerPort: 80
EOF

cat <<EOF > /tmp/argocd-apps/$APP_PATH/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: $APP_NAME
spec:
  selector:
    app: $APP_NAME
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
EOF

# Commit and push changes
cd /tmp/argocd-apps
git add .
git commit -m "Add initial manifests for $APP_NAME"
git push origin main

echo "GitLab repository setup successfully!"