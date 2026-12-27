#ENTER SUDO MODE
sudo -s

printf "overlay\nbr_netfilter\n" >> /etc/modules-load.d/containerd.conf

modprobe overlay
modprobe br_netfilter

printf "net.bridge.bridge-nf-call-iptables = 1\nnet.ipv4.ip_forward = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\n" >> /etc/sysctl.d/99-kubernetes-cri.conf

sysctl --system

wget https://github.com/containerd/containerd/releases/download/v1.7.18/containerd-1.7.18-linux-amd64.tar.gz -P /tmp/
tar Cxzvf /usr/local /tmp/containerd-1.7.18-linux-amd64.tar.gz
wget https://raw.githubusercontent.com/containerd/containerd/main/containerd.service -P /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now containerd

wget https://github.com/opencontainers/runc/releases/download/v1.1.13/runc.amd64 -P /tmp/
install -m 755 /tmp/runc.amd64 /usr/local/sbin/runc

wget https://github.com/containernetworking/plugins/releases/download/v1.5.0/cni-plugins-linux-amd64-v1.5.0.tgz -P /tmp/
mkdir -p /opt/cni/bin
tar Cxzvf /opt/cni/bin /tmp/cni-plugins-linux-amd64-v1.5.0.tgz

mkdir -p /etc/containerd
containerd config default | tee /etc/containerd/config.toml   # manually edit and change SystemdCgroup to true on line 125 (might change)
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' "/etc/containerd/config.toml" #automated change for above
systemctl restart containerd

swapoff -a  # just disable it in /etc/fstab instead

apt-get update
apt-get install -y apt-transport-https ca-certificates curl

# mkdir -p -m 755 /etc/apt/keyrings
# curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.26/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
# echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.26/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
#
# NEED TO UPDATE TO BELOW
# # Create the keyrings directory if it doesn't exist
sudo mkdir -p -m 755 /etc/apt/keyrings

# # Download the key for v1.28 (which has a valid key) but we'll still use v1.26 repo
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

# # Add the repository for v1.26 using the newer key
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.26/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
#
apt-get update

apt-get install -y kubelet=1.26.1-1.1 kubeadm=1.26.1-1.1 kubectl=1.26.1-1.1
apt-mark hold kubelet kubeadm kubectl

free -m

################### ONLY ON CONTROL NODE | control plane install:
kubeadm init --pod-network-cidr 10.10.0.0/16 --kubernetes-version 1.26.1 --node-name $(hostname)

# EXIT SUDO MODE
exit

mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/tigera-operator.yaml
wget https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/custom-resources.yaml
# vi custom-resources.yaml # edit the CIDR for pods if its custom (to 10.10.0.0/16 in this case)
sed -i 's/192.168.0.0/10.10.0.0/g' "custom-resources.yaml"
kubectl apply -f custom-resources.yaml

kubeadm token create --print-join-command

# REMOVE TAINT TO ENABLE SCHEDULING ON CONTROL PLANE
kubectl taint nodes $(hostname) node-role.kubernetes.io/control-plane:NoSchedule-