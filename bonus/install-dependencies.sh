#!/bin/bash

set -e  # Exit immediately if a command exits with a non-zero status

# Update package index
sudo apt update -y

# Install required dependencies
sudo apt install -y apt-transport-https ca-certificates curl software-properties-common

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt update -y
    sudo apt install -y docker-ce docker-ce-cli containerd.io
    sudo usermod -aG docker $USER
    echo "Docker installed successfully. Please log out and log back in to apply the user group changes."
else
    echo "Docker is already installed. Skipping..."
fi

# Install kubectl
if ! command -v kubectl &> /dev/null; then
    echo "Installing kubectl..."
    curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kubernetes-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/kubernetes-archive-keyring.gpg] https://apt.kubernetes.io/ kubernetes-xenial main" | sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null
    sudo apt update -y
    sudo apt install -y kubectl
    echo "kubectl installed successfully."
else
    echo "kubectl is already installed. Skipping..."
fi

# Install Helm
if ! command -v helm &> /dev/null; then
    echo "Installing Helm..."
    curl -fsSL https://baltocdn.com/helm/signing.asc | sudo gpg --dearmor -o /usr/share/keyrings/helm-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/helm-keyring.gpg] https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list > /dev/null
    sudo apt update -y
    sudo apt install -y helm
    echo "Helm installed successfully."
else
    echo "Helm is already installed. Skipping..."
fi

# Verify installations
echo "Checking installed versions:"
docker --version || echo "Docker installation failed"
kubectl version --client || echo "kubectl installation failed"
helm version || echo "Helm installation failed"

echo "Installation complete!"
