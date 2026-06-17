# Fix kube-bench Findings

## Context

A security audit has identified the following CIS Benchmark failures in the cluster.
You do **not** need to run `kube-bench` — the findings are listed below.

```
[FAIL] 4.2.1  Ensure that the --anonymous-auth argument is set to false (kubelet)
[FAIL] 4.2.2  Ensure that the --authorization-mode argument is not set to AlwaysAllow (kubelet)
[FAIL] 2.1    Ensure that the --client-cert-auth argument is set to true (etcd)
[FAIL] 1.3.7  Ensure that the --bind-address argument is set to 127.0.0.1 (scheduler)
```

## Task

Fix **all four** findings:

### Finding 4.2.1 + 4.2.2 — Kubelet

Edit `/var/lib/kubelet/config.yaml`:
```yaml
authentication:
  anonymous:
    enabled: false      # was: true
authorization:
  mode: Webhook         # was: AlwaysAllow
```

Then restart kubelet:
```bash
systemctl daemon-reload && systemctl restart kubelet
```

### Finding 2.1 — etcd

Edit `/etc/kubernetes/manifests/etcd.yaml`:
```
--client-cert-auth=true   # was: false
```

### Finding 1.3.7 — Scheduler

Edit `/etc/kubernetes/manifests/kube-scheduler.yaml`:
```
--bind-address=127.0.0.1  # was: 0.0.0.0
```

## Verify

```bash
systemctl is-active kubelet

# Kubelet: anonymous must be false
python3 -c "import yaml; c=yaml.safe_load(open('/var/lib/kubelet/config.yaml')); print(c['authentication']['anonymous'])"

# etcd: client-cert-auth must be true
grep client-cert-auth /etc/kubernetes/manifests/etcd.yaml

# Scheduler: bind-address must be 127.0.0.1
grep bind-address /etc/kubernetes/manifests/kube-scheduler.yaml

kubectl get nodes
```
