#!/bin/bash

# Source environment variables
source ./env.sh

# Check if necessary environment variables are set
if [ -z "$GITLAB_REPO_URL" ] || [ -z "$GITLAB_USERNAME" ] || [ -z "$GITLAB_ACCESS_TOKEN" ] || [ -z "$APP_NAME" ] || [ -z "$APP_PATH" ]; then
  echo "Error: Missing required environment variables!"
  exit 1
fi

# Define the temporary directory to clone the repo
CLONE_DIR="/tmp/argocd-apps"

# Remove the existing directory if it exists
if [ -d "$CLONE_DIR" ]; then
  echo "Directory $CLONE_DIR already exists, removing it..."
  rm -rf $CLONE_DIR
fi

# Clone the repository (use token for authentication)
echo "Cloning GitLab repository..."
REPO_URL=${GITLAB_REPO_URL#*://}
GIT_REPO_URL_WITH_TOKEN="http://$GITLAB_USERNAME:$GITLAB_ACCESS_TOKEN@$REPO_URL"
git clone $GIT_REPO_URL_WITH_TOKEN $CLONE_DIR

# Create manifest directory
mkdir -p $CLONE_DIR/$APP_PATH

# Add sample manifests
cat <<EOF > $CLONE_DIR/$APP_PATH/myapp-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP_NAME
spec:
  replicas: 
  selector:
    matchLabels:
      app: $APP_NAME
  template:
    metadata:
      labels:
        app: $APP_NAME
    spec:
      containers:
      - name: wil-playground
        image: wil42/playground:v2
        ports:
        - containerPort: 8888
---
apiVersion: v1
kind: Service
metadata:
  name: $APP_NAME
spec:
  selector:
    app: $APP_NAME
  type: NodePort
  ports:
  - nodePort: 30080
    port: 8888
    protocol: TCP
    targetPort: 8888
EOF

# Commit and push changes
cd $CLONE_DIR
git add .
git commit -m "Add initial manifests for $APP_NAME"
git push origin main

echo "GitLab repository setup successfully!"
