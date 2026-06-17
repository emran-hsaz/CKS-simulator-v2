# Answer — Fix kube-bench Findings

## Fix 4.2.1 + 4.2.2 — Kubelet anonymous-auth and authorization-mode

```bash
vi /var/lib/kubelet/config.yaml
```

Find and set:
```yaml
authentication:
  anonymous:
    enabled: false        # 4.2.1 fix
  webhook:
    enabled: true
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: Webhook           # 4.2.2 fix
```

```bash
systemctl daemon-reload
systemctl restart kubelet
systemctl is-active kubelet
```

## Fix 2.1 — etcd client-cert-auth

```bash
vi /etc/kubernetes/manifests/etcd.yaml
# Change: --client-cert-auth=false  →  --client-cert-auth=true
```

etcd restarts automatically as a static Pod (wait ~30s).

## Fix 1.3.7 — Scheduler bind-address

```bash
vi /etc/kubernetes/manifests/kube-scheduler.yaml
# Change: --bind-address=0.0.0.0  →  --bind-address=127.0.0.1
```

Scheduler restarts automatically as a static Pod.

## Verify all fixes

```bash
# Kubelet
python3 -c "import yaml; c=yaml.safe_load(open('/var/lib/kubelet/config.yaml')); print(c['authentication']['anonymous']['enabled'], c['authorization']['mode'])"
# Expected: False Webhook

# etcd
grep client-cert-auth /etc/kubernetes/manifests/etcd.yaml
# Expected: --client-cert-auth=true

# Scheduler
grep bind-address /etc/kubernetes/manifests/kube-scheduler.yaml
# Expected: --bind-address=127.0.0.1

kubectl get nodes
```

## Key Concepts

- CIS Benchmark checks are numbered: `<component>.<section>.<check>`
- `client-cert-auth=true` on etcd = only mTLS clients with valid certs can connect
- Kubelet `anonymous: false` + `mode: Webhook` = all requests must be authenticated + authorized via API server
- Scheduler `bind-address=127.0.0.1` = metrics endpoint only reachable locally (not exposed to network)
- You do NOT need to run `kube-bench` — just read the findings and fix each file

## 📚 Documentation

- https://kubernetes.io/docs/reference/access-authn-authz/kubelet-authn-authz/
- https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#securing-etcd-clusters
- https://www.cisecurity.org/benchmark/kubernetes
- https://github.com/aquasecurity/kube-bench
