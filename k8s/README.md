# Hướng Dẫn Cài Đặt Kubernetes Cluster

Hướng dẫn chi tiết để cài đặt Kubernetes cluster trên Ubuntu sử dụng kubeadm.

## 🚀 Các Bước Cài Đặt

### 1. Cập Nhật Hệ Thống

```bash
# Cập nhật danh sách package và nâng cấp hệ thống
sudo apt update
sudo apt upgrade -y
```

### 2. Tắt Swap (Kubernetes yêu cầu)

```bash
# Kubernetes yêu cầu swap phải tắt để đảm bảo performance và stability
sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab
```

### 3. Bật Các Module Kernel Cần Cho Kubernetes

```bash
# Load các module kernel cần thiết
cat <<EOF | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter
```

### 4. Cấu Hình Kernel Modules Cho Networking

```bash
# Cấu hình sysctl cho Kubernetes networking
sudo tee /etc/sysctl.d/k8s.conf<<EOF
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
EOF

sudo sysctl --system
```

### 5. Cài Đặt Container Runtime (Containerd)

```bash
# Containerd là container runtime được khuyến nghị cho Kubernetes
sudo apt install -y containerd
sudo mkdir -p /etc/containerd
sudo containerd config default | sudo tee /etc/containerd/config.toml
sudo systemctl restart containerd
sudo systemctl enable containerd

# Cấu hình SystemdCgroup
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml

# Kiểm tra version containerd
containerd --version
```

#### 5.1 Cài Đặt CNI Plugins và BuildKit

```bash
# Cài đặt nerdctl
wget https://github.com/containerd/nerdctl/releases/download/v1.5.0/nerdctl-1.5.0-linux-amd64.tar.gz
tar -zxf nerdctl-1.5.0-linux-amd64.tar.gz nerdctl
sudo mv nerdctl /usr/bin/nerdctl
rm nerdctl-1.5.0-linux-amd64.tar.gz

# Cài đặt CNI plugins
wget https://github.com/containernetworking/plugins/releases/download/v1.3.0/cni-plugins-linux-amd64-v1.3.0.tgz
sudo mkdir -p /opt/cni/bin/
sudo tar -zxf cni-plugins-linux-amd64-v1.3.0.tgz -C /opt/cni/bin/
rm cni-plugins-linux-amd64-v1.3.0.tgz

# Cài đặt BuildKit
wget https://github.com/moby/buildkit/releases/download/v0.12.2/buildkit-v0.12.2.linux-amd64.tar.gz
tar -zxvf buildkit-v0.12.2.linux-amd64.tar.gz
sudo mv bin/* /usr/bin/
rm buildkit-v0.12.2.linux-amd64.tar.gz

# Tạo service cho BuildKit
sudo tee /etc/systemd/system/buildkit.service <<EOF
[Unit]
Description=BuildKit
After=network.target

[Service]
ExecStart=/usr/bin/buildkitd
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable buildkit
sudo systemctl start buildkit
```

### 6. Thêm Kubernetes Repository

```bash
# Thêm Google Cloud repository cho Kubernetes packages
sudo apt update
sudo apt install -y apt-transport-https ca-certificates curl

curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /" | sudo tee /etc/apt/sources.list.d/kubernetes.list

sudo apt update
```

### 7. Cài Đặt Kubernetes Components

```bash
# Cài đặt kubelet (node agent), kubeadm (bootstrap tool), kubectl (CLI)
sudo apt install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl
```

### 8. Khởi Tạo Kubernetes Control Plane

```bash
# Khởi tạo cluster với pod network CIDR 10.244.0.0/16 (cho Flannel)
sudo kubeadm init --pod-network-cidr=10.244.0.0/16 --ignore-preflight-errors=all
```

### 9. Cấu Hình kubectl

```bash
# Sao chép kubeconfig để user có thể sử dụng kubectl
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Cấu hình này để node master có thể chạy dc pod luôn
kubectl taint nodes --all node-role.kubernetes.io/master-
kubectl taint nodes --all node-role.kubernetes.io/control-plane-
```

### 10. Cài Đặt Pod Network Plugin (Flannel)

```bash
# Cài đặt Flannel CNI plugin để pods có thể giao tiếp với nhau
kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml
```

### 11. Cài Đặt CRICTL (Container Runtime Interface tools)

```bash
# Cài đặt crictl để debug và troubleshoot containers
VERSION="v1.30.0"
curl -L https://github.com/kubernetes-sigs/cri-tools/releases/download/${VERSION}/crictl-${VERSION}-linux-amd64.tar.gz -o crictl.tar.gz

sudo tar zxvf crictl.tar.gz -C /usr/local/bin
rm crictl.tar.gz
```

## 🔄 Chuyển Từ Docker Sang nerdctl

Nếu bạn quen với Docker, đây là cách chuyển sang nerdctl:

| Docker Command | nerdctl Equivalent |
|----------------|-------------------|
| `docker build -t image .` | `sudo nerdctl -n k8s.io build -t image .` |
| `docker run image` | `sudo nerdctl -n k8s.io run image` |
| `docker images` | `sudo ctr -n k8s.io images ls` |
| `docker ps` | `sudo ctr -n k8s.io containers ls` |

**Quan trọng**: Luôn sử dụng namespace `k8s.io` khi build images để Kubernetes có thể truy cập chúng.

## ✅ Kiểm Tra Cài Đặt

Sau khi hoàn thành các bước trên, chạy các lệnh sau để kiểm tra:

```bash
# Kiểm tra trạng thái nodes
kubectl get nodes

# Kiểm tra pods trong tất cả namespaces
kubectl get pods -A

# Kiểm tra containers đang chạy
sudo crictl ps
```

## 🌐 Cài Đặt Ingress Controller

Để cho phép external traffic vào cluster và quản lý routing, cài đặt Ingress NGINX Controller:

```bash
# Cài đặt Ingress NGINX Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.1/deploy/static/provider/cloud/deploy.yaml

# Kiểm tra trạng thái cài đặt
kubectl get pods -n ingress-nginx
```
## 🔧 Các Lệnh Hữu Ích

### Kiểm tra logs (nếu cần debug)
```bash
# Tìm container ID của kube-apiserver
sudo crictl ps -a | grep kube-apiserver

# Xem logs (thay CONTAINER_ID bằng ID thực tế)
# sudo crictl logs CONTAINER_ID
```

### Build và Quản Lý Images

> **⚠️ Lưu ý**: Vì Kubernetes sử dụng Containerd làm container runtime, bạn cần sử dụng `nerdctl` thay vì Docker để build images. nerdctl tương thích với Docker CLI nên cú pháp tương tự.

```bash
# Build image sử dụng nerdctl trong namespace k8s.io (để Kubernetes có thể sử dụng)
sudo nerdctl -n k8s.io build -t your-image-name /path/to/dockerfile

# Kiểm tra images trong namespace k8s.io
sudo ctr -n k8s.io images ls

# Kiểm tra images trong namespace default
sudo ctr images ls
```

### Quản Lý Cluster

```bash
# Reset cluster (nếu cần cài đặt lại)
sudo kubeadm reset

# Lấy join command cho worker nodes
kubeadm token create --print-join-command
```

## 🚀 Deploy và Quản Lý Applications

### Deploy Tất Cả Resources

```bash
# Deploy toàn bộ Kubernetes manifests trong thư mục k8s
kubectl apply -f ./k8s/ --recursive
```

### Build và Push Images

```bash
# Build tất cả service images sử dụng nerdctl
sudo nerdctl -n k8s.io build -t k8s-identity /home/vnr/HRM_Core/VNG_K8S/pms-identityserver-identity
sudo nerdctl -n k8s.io build -t k8s-nginx /home/vnr/HRM_Core/VNG_K8S/pms_fe
sudo nerdctl -n k8s.io build -t k8s-hreapi /home/vnr/HRM_Core/VNG_K8S/pms-hre-api
sudo nerdctl -n k8s.io build -t k8s-evaapi /home/vnr/HRM_Core/VNG_K8S/pms-evaluation-api
sudo nerdctl -n k8s.io build -t k8s-sysapi /home/vnr/HRM_Core/VNG_K8S/pms-system-api
sudo nerdctl -n k8s.io build -t k8s-notify /home/vnr/HRM_Core/VNG_K8S/pms-notification-api
sudo nerdctl -n k8s.io build -t k8s-sharedapi /home/vnr/HRM_Core/VNG_K8S/pms-shared-api
sudo nerdctl -n k8s.io build -t k8s-health /home/vnr/HRM_Core/VNG_K8S/pms-healthchecks-ui
sudo nerdctl -n k8s.io build -t k8s-worker /home/vnr/HRM_Core/VNG_K8S/pms-worker-host
sudo nerdctl -n k8s.io build -t k8s-workereva /home/vnr/HRM_Core/VNG_K8S/pms-service-worker-eva
```

### Rolling Restart Deployments

```bash
# Restart từng deployment để áp dụng image mới
kubectl rollout restart deployment identity -n hrm
kubectl rollout restart deployment nginx-gateway -n hrm
kubectl rollout restart deployment hreapi -n hrm
kubectl rollout restart deployment evaapi -n hrm
kubectl rollout restart deployment sysapi -n hrm
kubectl rollout restart deployment notify -n hrm
kubectl rollout restart deployment sharedapi -n hrm
kubectl rollout restart deployment health -n hrm
kubectl rollout restart deployment worker -n hrm
kubectl rollout restart deployment workereva -n hrm
```

### Xóa và Redeploy Deployments

```bash
# Xóa deployments (khi cần force update hoặc troubleshoot)
kubectl delete deployment nginx-gateway -n hrm
kubectl delete deployment hreapi -n hrm
kubectl delete deployment evaapi -n hrm
kubectl delete deployment sysapi -n hrm
kubectl delete deployment notify -n hrm
kubectl delete deployment sharedapi -n hrm
kubectl delete deployment health -n hrm
kubectl delete deployment worker -n hrm
kubectl delete deployment workereva -n hrm
```

### Quản Lý Persistent Volumes

```bash
# Edit PVC để thay đổi storage size hoặc các settings khác
kubectl edit pvc resources-pvc -n hrm

# Kiểm tra trạng thái PV và PVC
kubectl get pv,pvc -n hrm
```

## 📋 Workflow Triển Khai

### Deploy Lần Đầu

```bash
# 1. Deploy infrastructure và configs
kubectl apply -f ./k8s/ --recursive

# 2. Build images
sudo nerdctl -n k8s.io build -t k8s-identity /home/vnr/HRM_Core/VNG_K8S/pms-identityserver-identity
# ... build các images khác ...

# 3. Restart deployments để pull images mới
kubectl rollout restart deployment identity -n hrm
# ... restart các deployments khác ...
```

### Update Code

```bash
# 1. Build lại image với code mới
sudo nerdctl -n k8s.io build -t k8s-hreapi /home/vnr/HRM_Core/VNG_K8S/pms-hre-api

# 2. Rolling restart deployment tương ứng
kubectl rollout restart deployment hreapi -n hrm

# 3. Theo dõi rollout status
kubectl rollout status deployment hreapi -n hrm
```

### Troubleshooting Deployment

```bash
# Kiểm tra pod status
kubectl get pods -n hrm

# Xem logs của pod bị lỗi
kubectl logs -f deployment/hreapi -n hrm

# Describe pod để xem events và status
kubectl describe pod <pod-name> -n hrm

# Nếu cần force redeploy
kubectl delete deployment hreapi -n hrm
kubectl apply -f ./k8s/ --recursive
```

## ⚠️ Lưu Ý Quan Trọng

1. **Tắt Swap**: Kubernetes yêu cầu swap phải được tắt vĩnh viễn
2. **Firewall**: Đảm bảo các port cần thiết được mở (6443, 2379-2380, 10250-10259, v.v.)
3. **Container Runtime**: Containerd được cấu hình để sử dụng systemd cgroup driver
4. **Network Plugin**: Flannel được sử dụng với CIDR 10.244.0.0/16
5. **🚨 Sử dụng nerdctl thay vì Docker**: Kubernetes với Containerd sử dụng `nerdctl` để build và quản lý images, không phải Docker. nerdctl tương thích với Docker CLI nên các lệnh build tương tự nhưng cần chỉ định namespace `k8s.io`

## 📺 Cài Đặt K9s (Kubernetes CLI UI)

K9s là một terminal UI mạnh mẽ để quản lý Kubernetes clusters, giúp visualize và tương tác với resources dễ dàng hơn.

### Cài Đặt K9s

```bash
# Download và cài đặt K9s
curl -sS https://webinstall.dev/k9s | bash

# Hoặc cài đặt từ GitHub releases
VERSION=$(curl -s https://api.github.com/repos/derailed/k9s/releases/latest | grep tag_name | cut -d '"' -f 4)
wget https://github.com/derailed/k9s/releases/download/${VERSION}/k9s_Linux_amd64.tar.gz
tar -zxvf k9s_Linux_amd64.tar.gz
sudo mv k9s /usr/local/bin/
rm k9s_Linux_amd64.tar.gz

# Kiểm tra version
k9s version
```

### Sử Dụng K9s Cơ Bản

```bash
# Mở K9s với kubectl context hiện tại
k9s
```
## 🐛 Troubleshooting

- Nếu gặp lỗi với containerd, kiểm tra cấu hình trong `/etc/containerd/config.toml`
- Nếu pods không start được, kiểm tra network plugin và CNI plugins
- Sử dụng `kubectl describe pod <pod-name>` để debug chi tiết

## 📚 Tài Liệu Tham Khảo

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [kubeadm Documentation](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/)
- [Containerd Documentation](https://containerd.io/docs/)
