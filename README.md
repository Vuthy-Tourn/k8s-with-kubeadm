# Kubernetes Cluster Setup using kubeadm (Automated with Ansible)

This project automates the installation of a Kubernetes cluster on Ubuntu 20.04 using kubeadm and Ansible.

It follows the [DigitalOcean: Create a Kubernetes Cluster with kubeadm](https://www.digitalocean.com/community/tutorials/how-to-create-a-kubernetes-cluster-using-kubeadm-on-ubuntu-20-04).

---

# 📌 Project Overview

This setup provisions:

- 3 Control Plane Nodes
- Multiple Worker Nodes
- Container Runtime Installation ( Docker engine)
- kubeadm, kubelet, kubectl
- Flannel CNI Networking
- Automated Worker Join Process

---

# 📁 Project Structure

```
kube-cluster/
│
├── inventory.ini
├── Justfile
│
└── playbooks/
    ├── initial.yml
    ├── kube-dependencies.yml
    ├── control-planes.yml
    └── workers.yml
```

---

# 🖥️ Server Requirements

Each node must have:

- Ubuntu 20.04 / 22.04 (all nodes)
- **Control Plane Nodes (Masters)**: 2 CPU, 4–8 GB RAM
- **Worker Nodes**: 1 CPU, 2–4 GB RAM
- **Minimum 3 Control Plane + 2 Workers** for HA
- Local machine which Ansible is installed

---

# ⚙️ Inventory Configuration

Edit `inventory.ini`:

```ini
[control_plane]
control1 ansible_host=control_1_plane_ip ansible_user=root
control2 ansible_host=control_2_plane_ip ansible_user=root
control3 ansible_host=control_3_plane_ip ansible_user=root

[workers]
worker1 ansible_host=worker_1_ip ansible_user=root
worker2 ansible_host=worker_2_ip ansible_user=root

[all:vars]
ansible_python_interpreter=/usr/bin/python3
```

---

# 🚀 Installation Steps (Run in Order)

Run all commands from the project root directory.

---

## 1️⃣ Create Non-Root User

```bash
ansible-playbook -i inventory.ini playbooks/initial.yml
```

This will:

- Create a non-root sudo user
- Configure SSH access
- Allow passwordless sudo

---

## 2️⃣ Install Kubernetes Dependencies

```bash
ansible-playbook -i inventory.ini playbooks/kube-dependencies.yml
```

This installs:

- Container runtime (Docker or containerd)
- kubeadm
- kubelet
- kubectl
- Required kernel modules and settings

---

## 3️⃣ Initialize Control Plane

```bash
ansible-playbook -i inventory.ini playbooks/control-planes.yml
```

This will:

- Run `kubeadm init`
- Configure kubeconfig
- Install Flannel CNI network

---

## 4️⃣ Join Worker Nodes

```bash
ansible-playbook -i inventory.ini playbooks/workers.yml
```

Workers will join using the generated `kubeadm join` command.

---

Or use the **Justfile** to run them directly with the `just` command.

## Installation of Just command

```bash
sudo apt install snap
sudo snap install just --classic
```


---

## ⚡ Optional: Automation with Justfile

Create a file called `Justfile` in the project root:

```make
initial-setup:
    ansible-playbook -i inventory.ini playbooks/initial.yml

dependencies-install:
    ansible-playbook -i inventory.ini playbooks/kube-dependencies.yml

control-plane-setup:
    ansible-playbook -i inventory.ini playbooks/control-planes.yml

worker-setup:
    ansible-playbook -i inventory.ini playbooks/workers.yml
```

Run commands directly:

```bash
just initial-setup
just dependencies-install
just control-plane-setup
just worker-setup
```

This allows you to run all playbooks easily without typing the full Ansible command each time.

---


# 🔍 Verify Cluster

SSH into control plane node:

```bash
kubectl get nodes
```

Expected output:

```
NAME       STATUS   ROLES           AGE   VERSION
control1   Ready    control-plane   XXm   v1.xx.x
control2   Ready    control-plane   XXm   v1.xx.x
control3   Ready    control-plane   XXm   v1.xx.x
worker1    Ready    <none>          XXm   v1.xx.x
worker2    Ready    <none>          XXm   v1.xx.x
```

---

# 🧪 Test Deployment

Deploy NGINX:

```bash
kubectl create deployment nginx --image=nginx
kubectl expose deployment nginx --type=NodePort --port=80
kubectl get svc
```

Access in browser:

```
http://<worker-node-ip>:<nodePort>
```

---

# 🧹 Reset Cluster (Optional)

On all nodes:

```bash
kubeadm reset -f
```

On control plane:

```bash
rm -rf $HOME/.kube
```