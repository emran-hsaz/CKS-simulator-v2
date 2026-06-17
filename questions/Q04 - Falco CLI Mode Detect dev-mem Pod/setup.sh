#!/bin/bash
echo "Setting up Q4 — Falco CLI + /dev/mem pods..."
kubectl create namespace sensors --dry-run=client -o yaml | kubectl apply -f -

# Create 3 pods: cpu, nvidia, amd — one of them reads /dev/mem
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: sensor-cpu
  namespace: sensors
  labels:
    sensor: cpu
spec:
  containers:
    - name: sensor
      image: busybox:latest
      command:
        - sh
        - -c
        - |
          while true; do
            cat /dev/mem 2>/dev/null || echo "cpu: attempted /dev/mem"
            sleep 5
          done
      securityContext:
        privileged: true
---
apiVersion: v1
kind: Pod
metadata:
  name: sensor-nvidia
  namespace: sensors
  labels:
    sensor: nvidia
spec:
  containers:
    - name: sensor
      image: busybox:latest
      command:
        - sh
        - -c
        - |
          while true; do
            echo "nvidia: running normally"
            sleep 5
          done
---
apiVersion: v1
kind: Pod
metadata:
  name: sensor-amd
  namespace: sensors
  labels:
    sensor: amd
spec:
  containers:
    - name: sensor
      image: busybox:latest
      command:
        - sh
        - -c
        - |
          while true; do
            echo "amd: running normally"
            sleep 5
          done
YAML

# Stop the falco daemon so student must use CLI
systemctl stop falco 2>/dev/null || true
systemctl disable falco 2>/dev/null || true

kubectl wait --for=condition=Ready pod/sensor-cpu pod/sensor-nvidia pod/sensor-amd \
  -n sensors --timeout=60s 2>/dev/null || true

echo ""
echo "Done."
echo "3 pods are running in namespace 'sensors': sensor-cpu, sensor-nvidia, sensor-amd"
echo ""
echo "IMPORTANT: Falco is NOT running as a daemon (systemctl status falco = inactive)"
echo "You must use the Falco CLI directly to detect the bad pod."
