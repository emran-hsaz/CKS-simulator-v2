#!/bin/bash
MARKS=5
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
pass() { echo -e "  ${GREEN}✔ CORRECT${NC}  $1"; }
fail() { echo -e "  ${RED}✘ WRONG${NC}    $1"; }
hdr()  { echo ""; echo -e "${CYAN}════════════════════════════════════════════════${NC}"; echo -e "${BOLD}$1${NC}"; echo -e "${CYAN}════════════════════════════════════════════════${NC}"; }
score_line() {
  local s=$1 t=$2 p=0; [ "$t" -gt 0 ] && p=$(( s * 100 / t ))
  if [ "$s" -eq "$t" ]; then echo -e "\n  ${GREEN}${BOLD}Score: $s/$t ($p%) — Perfect!${NC}\n"
  elif [ "$s" -gt 0 ]; then  echo -e "\n  ${YELLOW}${BOLD}Score: $s/$t ($p%) — Keep going!${NC}\n"
  else                        echo -e "\n  ${RED}${BOLD}Score: $s/$t ($p%) — Try again!${NC}\n"; fi
}
chk() { if [ "$2" = "true" ]; then pass "$1"; return 0; else fail "$1"; return 1; fi; }

score=0; total=5
hdr "Q1 | Fix kube-bench Findings (5 pts)"

# 4.2.1 kubelet anonymous
anon=$(python3 -c "import yaml; c=yaml.safe_load(open('/var/lib/kubelet/config.yaml')); print(c.get('authentication',{}).get('anonymous',{}).get('enabled','?'))" 2>/dev/null)
chk "4.2.1 Kubelet anonymous-auth = false" \
  "$([ "$anon" = "False" ] || [ "$anon" = "false" ] && echo true || echo false)" && ((score++))

# 4.2.2 kubelet authorization mode
mode=$(python3 -c "import yaml; c=yaml.safe_load(open('/var/lib/kubelet/config.yaml')); print(c.get('authorization',{}).get('mode','?'))" 2>/dev/null)
chk "4.2.2 Kubelet authorization-mode = Webhook" \
  "$([ "$mode" = "Webhook" ] && echo true || echo false)" && ((score++))

# 2.1 etcd client-cert-auth
chk "2.1 etcd --client-cert-auth=true" \
  "$(grep -q 'client-cert-auth=true' /etc/kubernetes/manifests/etcd.yaml 2>/dev/null && echo true || echo false)" && ((score++))

# 1.3.7 scheduler bind-address
chk "1.3.7 Scheduler --bind-address=127.0.0.1" \
  "$(grep -q 'bind-address=127.0.0.1' /etc/kubernetes/manifests/kube-scheduler.yaml 2>/dev/null && echo true || echo false)" && ((score++))

# kubelet running
chk "Kubelet is active after changes" \
  "$(systemctl is-active kubelet 2>/dev/null | grep -q '^active' && echo true || echo false)" && ((score++))

score_line $score $total
