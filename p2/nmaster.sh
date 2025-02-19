#!/bin/bash

# Update the system
sudo apt-get update -y
sudo apt-get upgrade -y

# Install K3s on the master node
curl -sfL https://get.k3s.io | sh -

# Make sure kubectl is set up for the vagrant user
sudo mkdir -p /home/vagrant/.kube
sudo cp /etc/rancher/k3s/k3s.yaml /home/vagrant/.kube/config
sudo chown -R vagrant:vagrant /home/vagrant/.kube/config
echo "export KUBECONFIG=/home/vagrant/.kube/config" >> /home/vagrant/.bashrc

source /home/vagrant/.bashrc

kubectl apply -f /vagrant/confs/

# Get the token for worker node to join
# sudo cat /var/lib/rancher/k3s/server/node-token > /vagrant/token