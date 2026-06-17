#!/bin/bash
echo "Setting up Q2 — Docker insecure TCP via systemd..."

# Create the insecure docker systemd override (exposes TCP)
mkdir -p /etc/systemd/system/docker.service.d/
cat > /etc/systemd/system/docker.service.d/override.conf << 'EOF'
[Service]
ExecStart=
ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:2375 --containerd=/run/containerd/containerd.sock
EOF

# Also add a test user to docker group
if ! id dockuser &>/dev/null; then
  useradd -m dockuser 2>/dev/null || true
fi
usermod -aG docker dockuser 2>/dev/null || true

systemctl daemon-reload 2>/dev/null || true
systemctl restart docker 2>/dev/null || true

echo "Done."
echo ""
echo "Docker is now exposed on TCP 0.0.0.0:2375 via systemd override:"
echo "  /etc/systemd/system/docker.service.d/override.conf"
echo ""
echo "User 'dockuser' has been added to the docker group."
echo ""
echo "Task:"
echo "  1. Remove the TCP flag from the systemd override file"
echo "  2. Remove dockuser from the docker group"
echo "  3. Restart docker"
