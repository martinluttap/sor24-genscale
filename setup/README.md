## Setup Cluster

It is recommended to read and modify shell scripts and run step by step or block by block and not run them directly

#### Setup control plane:
1. `setup/cluster/1.control-plane.sh`

#### Setup worker nodes (if needed):
2. `setup/cluster/2.worker-nodes.sh`

## Setup Storage

#### Setup nfs storage
1. On the nfs machine - `bash storage/1.nfs.sh`
#### Setup nfs pv and pvc in kubernetes
1. `kubectl create -f storage/2.nfs-pv.yaml` (Make sure to change ip to the nfs server)
2. `kubectl create -f storage/3.nfs-pvc.yaml`

## Setup Python deps

1. `pip3 install pandas matplotlib fpdf seaborn argparse numpy`

## Setup Nodejs

#### If nodejs is not installed on system
1. Install nvm
   1. `curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash`
   2. `source ~/.bashrc`
2. Install nodejs through nvm
   1. `nvm install 20.12.0`

#### If nodejs is installed

1. `cd into nodejs-backend`
2. Run `npm install`
3. When done, to start a development server:
   1. `npm run build:watch`
   2. `npm run dev` (on a different terminal)

## Setup React

1. `cd into react-interface`
2. Run `npm install`
3. Change the `SERVER_URL` in `react-interface/src/constants.ts` to NodeJS machine's public IP
   1. Use `curl ifconfig.me` to get your public IP
   2. Keep the PORT as `3333`
4. When done, to start development server:
   1. `npm run start`
   2. Press 'y' if the port is taken

## Setup Input Dataset (from chameleon object store):

1. Setup openstack `https://chameleoncloud.readthedocs.io/en/latest/technical/swift.html#managing-object-store-using-the-cli`
2. `unset OS_TOKEN` if error
3. Download dataset `openstack container save genscale-store`
4. Move dataset to `/mnt/nfs/data` (create data directory in the nfs shared folder and move all downloaded files inside it).

## BETA

1. Metrics Server
   1. `kubectl apply -f cluster/4.metrics-server.yaml`


# Apply RBAC first
kubectl apply -f hardware-detector-rbac.yaml

# Apply DaemonSet
kubectl apply -f hardware-detector-daemonset.yaml

# Check deployment
kubectl get daemonset hardware-detector
kubectl get pods -l app=hardware-detector

# Check logs
kubectl logs -l app=hardware-detector

# Verify annotations were added
kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.metadata.annotations.genscale\.io/hardware-id}{"\n"}{end}'