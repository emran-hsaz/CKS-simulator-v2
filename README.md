# CKS Exam Simulator 3 — Real Exam Twists

4 questions based on **real CKS exam twists** reported by candidates — the parts that tripped people up even when they knew the topic.

> These are NOT covered by CKS-Exam-Simulator or CKS-Exam-Simulator-2.

---

## Quick Start

```bash
git clone https://github.com/emran-hsaz/CKS-Exam-Simulator-3.git
cd CKS-Exam-Simulator-3
chmod +x cks setup-all check-all
```

---

## Workflow

```bash
./cks list           # see all 4 questions and marks
./cks setup <n>      # prepare cluster for question n
./cks q <n>          # read the question
                     # ... solve it ...
./cks check <n>      # grade your answer
./cks answer <n>     # show answer with docs links
./cks reset <n>      # clean up and retry
./setup-all          # set up ALL questions at once
./check-all          # grade ALL questions at once
```

---

## Questions

| # | Topic | Real Exam Twist | Marks |
|---|---|---|---|
| 1 | Fix kube-bench Findings | Not just kubelet — also etcd `client-cert-auth` and scheduler `bind-address`. No kube-bench tool provided — findings are listed | 5 |
| 2 | Docker Hardening — Remove TCP | TCP flag is in **systemd service override file** (`docker.service.d/override.conf`), NOT in `/etc/docker/daemon.json` | 4 |
| 3 | Cilium Ingress TLS + HTTP→HTTPS | Uses **Cilium** ingress class and annotation (`ingress.cilium.io/force-https`), not nginx. Test with `curl -v` expecting `301` | 5 |
| 4 | Falco CLI — Detect /dev/mem | Falco is **not running as a daemon** — must use CLI binary. 3 pods (cpu/nvidia/amd), only one is bad. Must copy macros from falco_rules.yaml | 4 |
| | **Total** | | **18** |

---

## Why these questions are tricky

**Q1 — kube-bench:** Candidates expect to fix only kubelet. The real exam also asks for `etcd client-cert-auth` and scheduler `bind-address`. The tool is NOT given — you work from the findings list.

**Q2 — Docker TCP:** Everyone checks `/etc/docker/daemon.json`. The TCP flag is hidden in the **systemd override file** at `/etc/systemd/system/docker.service.d/override.conf`. You must run `systemctl daemon-reload` after fixing it.

**Q3 — Cilium Ingress:** The exam uses Cilium as the CNI + Ingress controller, not nginx. The annotation is different: `ingress.cilium.io/force-https: "enabled"`. You verify with `curl -v http://url.example.com/` and look for `301 Moved Permanently`.

**Q4 — Falco CLI:** Falco is installed but `systemctl status falco` shows inactive. You must run `falco -r rules.yaml --duration-seconds=30` as a CLI command. The /dev/mem access happens at pod startup — you may need to wait for pods to restart.

---

## Companion Repos

| Repo | Questions | Topics |
|---|---|---|
| [CKS-Exam-Simulator](https://github.com/emran-hsaz/CKS-Exam-Simulator) | 16 | Core CKS topics |
| [CKS-Exam-Simulator-2](https://github.com/emran-hsaz/CKS-Exam-Simulator-2) | 9 | AppArmor, Seccomp, etcd encryption, gVisor, Istio, kube-bench, RBAC/CSR, binary verify, OPA |
| **CKS-Exam-Simulator-3** | **4** | **Real exam twists** |
