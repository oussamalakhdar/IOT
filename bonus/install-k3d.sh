#!/bin/bash

# Source environment variables
source ./env.sh

# Install k3d
echo "Installing k3d..."
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

# Create k3d cluster
echo "Creating k3d cluster..."
k3d cluster create $CLUSTER_NAME --api-port 6443 -p "80:80@loadbalancer" -p "443:443@loadbalancer"

echo "k3d cluster created successfully!"