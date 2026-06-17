#!/bin/bash
echo "Setting up Q1 — introducing kube-bench failures..."

# 1. Make kubelet anonymous auth = true (benchmark failure)
KUBELET_CONFIG="/var/lib/kubelet/config.yaml"
cp "$KUBELET_CONFIG" "${KUBELET_CONFIG}.bak.q1" 2>/dev/null || true
python3 - << 'EOF'
import yaml
try:
    with open('/var/lib/kubelet/config.yaml') as f:
        c = yaml.safe_load(f)
    c.setdefault('authentication', {}).setdefault('anonymous', {})['enabled'] = True
    c.setdefault('authorization', {})['mode'] = 'AlwaysAllow'
    with open('/var/lib/kubelet/config.yaml', 'w') as f:
        yaml.dump(c, f, default_flow_style=False)
    print("Kubelet: anonymous=true, mode=AlwaysAllow (insecure)")
except Exception as e:
    print(f"kubelet config: {e}")
EOF
systemctl restart kubelet 2>/dev/null || true

# 2. Make etcd client-cert-auth = false (benchmark failure)
ETCD="/etc/kubernetes/manifests/etcd.yaml"
cp "$ETCD" "${ETCD}.bak.q1" 2>/dev/null || true
sed -i 's/--client-cert-auth=true/--client-cert-auth=false/' "$ETCD" 2>/dev/null || true

# 3. Make scheduler bind-address insecure
SCHED="/etc/kubernetes/manifests/kube-scheduler.yaml"
cp "$SCHED" "${SCHED}.bak.q1" 2>/dev/null || true
sed -i 's/--bind-address=127.0.0.1/--bind-address=0.0.0.0/' "$SCHED" 2>/dev/null || true

sleep 5
echo ""
echo "Done. The following kube-bench findings have been introduced:"
echo "  [FAIL] 4.2.1  kubelet: anonymous-auth is not false"
echo "  [FAIL] 4.2.2  kubelet: authorization-mode is not Webhook"
echo "  [FAIL] 2.1    etcd: --client-cert-auth is not true"
echo "  [FAIL] 1.3.7  scheduler: --bind-address is not 127.0.0.1"
