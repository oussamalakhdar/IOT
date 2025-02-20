#!/bin/bash

sudo apt-get update -y
sudo apt-get install curl -y

# Get the token from the master node
TOKEN=$(cat /vagrant/token)
MASTER_IP="192.168.56.110"


# Install K3s on the worker node and join the cluster
sudo curl -sfL https://get.k3s.io | K3S_URL="https://${MASTER_IP}:6443" K3S_TOKEN=${TOKEN} sh -
