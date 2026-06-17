#!/bin/bash
cat > /etc/systemd/system/docker.service.d/override.conf << 'EOF'
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:2375 --containerd=/run/containerd/containerd.sock
EOF
usermod -aG docker dockuser 2>/dev/null || true
systemctl daemon-reload 2>/dev/null || true
systemctl restart docker 2>/dev/null || true
echo "Q2 reset done."
