#!/bin/bash
MARKS=4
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

score=0; total=4
hdr "Q4 | Falco CLI — Detect /dev/mem Pod (4 pts)"

chk "Falco rule file exists at /tmp/dev-mem-rule.yaml" \
  "$([ -f /tmp/dev-mem-rule.yaml ] && echo true || echo false)" && ((score++))

chk "Rule targets /dev/mem" \
  "$(grep -q 'dev/mem' /tmp/dev-mem-rule.yaml 2>/dev/null && echo true || echo false)" && ((score++))

# sensor-cpu is the bad pod — it must be gone or terminated
cpu_phase=$(kubectl get pod sensor-cpu -n sensors -o jsonpath='{.status.phase}' 2>/dev/null)
chk "Bad pod sensor-cpu is stopped/deleted" \
  "$([ -z "$cpu_phase" ] || [ "$cpu_phase" = "Succeeded" ] || [ "$cpu_phase" = "Failed" ] && echo true || echo false)" && ((score++))

# Good pods must still exist
nvidia_ok=$(kubectl get pod sensor-nvidia -n sensors --no-headers 2>/dev/null | wc -l)
amd_ok=$(kubectl get pod sensor-amd -n sensors --no-headers 2>/dev/null | wc -l)
chk "Good pods sensor-nvidia and sensor-amd are still running" \
  "$([ "$nvidia_ok" -ge 1 ] && [ "$amd_ok" -ge 1 ] && echo true || echo false)" && ((score++))

score_line $score $total
