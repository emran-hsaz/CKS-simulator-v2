# Falco CLI — Detect Pod Accessing /dev/mem and Scale Down

## Context

Namespace: `sensors`

Three pods are running: `sensor-cpu`, `sensor-nvidia`, `sensor-amd`

One of them is accessing `/dev/mem`. You need to identify which one and scale it down.

**Important:** Falco is **not running as a daemon**. You must use the Falco CLI directly.

```bash
systemctl status falco
# Expected: inactive (dead)
```

## Task

**Step 1 — Create a Falco rule file:**

```bash
cat > /tmp/dev-mem-rule.yaml << 'EOF'
- macro: open_read
  condition: (evt.type=open or evt.type=openat) and evt.is_open_read=true and fd.typechar='f' and fd.num>=0

- macro: is_container
  condition: container.id != host

- rule: Detect /dev/mem Access
  desc: Detects any container accessing /dev/mem
  condition: open_read and is_container and fd.name=/dev/mem
  output: "Container accessing /dev/mem (pod=%k8s.pod.name ns=%k8s.ns.name container=%container.name image=%container.image)"
  priority: WARNING
EOF
```

**Step 2 — Run Falco as CLI (not daemon):**

```bash
falco -r /tmp/dev-mem-rule.yaml --duration-seconds=30 2>/dev/null
```

Wait for output — you will see which pod name appears in the alert.

**Step 3 — Once you identify the bad pod, find its owning Deployment or scale it directly:**

```bash
# The pod is standalone — scale by deleting it or if it has an owner:
kubectl delete pod <bad-pod-name> -n sensors
# or if it's a Deployment:
kubectl scale deploy <name> -n sensors --replicas=0
```

## Verify

```bash
kubectl get pods -n sensors
# The bad pod must not be running
```
