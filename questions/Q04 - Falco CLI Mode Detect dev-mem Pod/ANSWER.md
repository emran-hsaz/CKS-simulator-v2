# Answer — Falco CLI: Detect /dev/mem Pod and Scale Down

## Step 1 — Confirm Falco daemon is NOT running

```bash
systemctl status falco
# inactive (dead) — you must use CLI
```

## Step 2 — Create a Falco rule file with macros from falco_rules.yaml

```bash
cat > /tmp/dev-mem-rule.yaml << 'EOF'
# Copy the open_read and is_container macros from /etc/falco/falco_rules.yaml
- macro: open_read
  condition: (evt.type=open or evt.type=openat) and evt.is_open_read=true and fd.typechar='f' and fd.num>=0

- macro: is_container
  condition: container.id != host

- rule: Detect /dev/mem Access
  desc: Detects any container accessing /dev/mem
  condition: open_read and is_container and fd.name=/dev/mem
  output: "ALERT /dev/mem accessed (pod=%k8s.pod.name ns=%k8s.ns.name container=%container.name)"
  priority: WARNING
EOF
```

## Step 3 — Run Falco as CLI and watch for alerts

```bash
# Run for 30 seconds — the read happens at startup so you may need to wait
falco -r /tmp/dev-mem-rule.yaml --duration-seconds=30 2>/dev/null

# If no output after 30s, run longer or check which pods are privileged:
kubectl get pods -n sensors -o yaml | grep -B5 'privileged: true'
```

Expected output:
```
ALERT /dev/mem accessed (pod=sensor-cpu ns=sensors container=sensor)
```

## Step 4 — Stop the bad pod

```bash
# Delete the standalone pod
kubectl delete pod sensor-cpu -n sensors --force --grace-period=0

# If it were a Deployment:
# kubectl scale deploy sensor-cpu -n sensors --replicas=0
```

## Step 5 — Verify

```bash
kubectl get pods -n sensors
# sensor-cpu should be gone
# sensor-nvidia and sensor-amd should still be Running
```

## Key Concepts — What makes this tricky

1. **Falco is not a daemon** — `systemctl status falco` shows inactive. You run it as a one-shot CLI command
2. **Copy macros from docs** — `open_read` and `is_container` are in `/etc/falco/falco_rules.yaml` or the Falco docs
3. **The read happens at startup** — you need to let the pods start first, then run Falco. The access happens when the pod initializes
4. **Only stop the bad pod** — do not delete sensor-nvidia or sensor-amd

## 📚 Documentation

- https://falco.org/docs/reference/rules/supported-fields/
- https://falco.org/docs/rules/
- https://falco.org/docs/getting-started/running/#falco-binary
