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
exists() { kubectl get "$1" -n "$2" >/dev/null 2>&1 && echo true || echo false; }
kget()   { kubectl get "$1" -n "$2" -o jsonpath="{$3}" 2>/dev/null; }

score=0; total=5
hdr "Q3 | Cilium Ingress TLS with HTTP→HTTPS Redirect (5 pts)"

chk "Ingress cilium-tls-ingress exists in cilium-tls" \
  "$(exists ingress/cilium-tls-ingress cilium-tls)" && ((score++))

ic=$(kget ingress/cilium-tls-ingress cilium-tls '.spec.ingressClassName')
chk "ingressClassName = cilium" \
  "$([ "$ic" = "cilium" ] && echo true || echo false)" && ((score++))

tls=$(kget ingress/cilium-tls-ingress cilium-tls '.spec.tls[0].secretName')
chk "TLS secret = cilium-tls-secret" \
  "$([ "$tls" = "cilium-tls-secret" ] && echo true || echo false)" && ((score++))

host=$(kget ingress/cilium-tls-ingress cilium-tls '.spec.rules[0].host')
chk "Host = app.example.com" \
  "$([ "$host" = "app.example.com" ] && echo true || echo false)" && ((score++))

# Check for force-https annotation (cilium specific)
annot=$(kubectl get ingress cilium-tls-ingress -n cilium-tls \
  -o jsonpath='{.metadata.annotations}' 2>/dev/null)
chk "force-https annotation is set" \
  "$(echo "$annot" | grep -q 'force-https\|ssl-redirect' && echo true || echo false)" && ((score++))

score_line $score $total
