sudo apt install nfs-kernel-server -y
sudo systemctl start nfs-kernel-server.service
sudo mkdir -p /mnt/nfs

echo "/mnt/nfs *(rw,no_subtree_check,no_root_squash,fsid=100)" | sudo tee /etc/exports
sudo exportfs -a