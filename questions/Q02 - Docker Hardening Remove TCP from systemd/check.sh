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

score=0; total=4
hdr "Q2 | Docker Hardening — Remove TCP from systemd (4 pts)"

# TCP flag must be gone from the override file
chk "TCP flag removed from systemd override file" \
  "$(grep -qv 'tcp://' /etc/systemd/system/docker.service.d/override.conf 2>/dev/null && echo true || echo false)" && ((score++))

# Port 2375 must not be listening
chk "TCP port 2375 is NOT listening" \
  "$(! ss -tlnp 2>/dev/null | grep -q ':2375' && echo true || echo false)" && ((score++))

# dockuser must not be in docker group
chk "dockuser is NOT in the docker group" \
  "$(! id dockuser 2>/dev/null | grep -q 'docker' && echo true || echo false)" && ((score++))

# Docker must still be running
chk "Docker daemon is still active after changes" \
  "$(systemctl is-active docker 2>/dev/null | grep -q '^active' && echo true || echo false)" && ((score++))

score_line $score $total
