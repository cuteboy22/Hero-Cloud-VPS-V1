#!/usr/bin/env bash
# HERO VPS PANEL - NOBITA EDITION
# Terminal dashboard for HERO CLOUD VPS V1.

set -u

APP_DIR="/opt/hero-cloud-v1"
PANEL_SERVICE="hero-cloud-v1"
LICENSE_SERVICE="cute-boy"
INSTALL_URL="https://raw.githubusercontent.com/cuteboy22/Hero-Cloud-VPS-V1/main/install.sh"

# ANSI colors
RESET='\033[0m'; BOLD='\033[1m'; DIM='\033[2m'
CYAN='\033[38;5;51m'; PURPLE='\033[38;5;141m'; YELLOW='\033[38;5;226m'
GREEN='\033[38;5;46m'; RED='\033[38;5;196m'; BLUE='\033[38;5;39m'
WHITE='\033[97m'; GRAY='\033[90m'

c() { printf '%b' "$1"; }
line() { printf '%b\n' "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"; }
have_systemctl() { command -v systemctl >/dev/null 2>&1; }

service_state() {
  if have_systemctl && systemctl is-active --quiet "$1" 2>/dev/null; then
    printf '%b' "${GREEN}● RUNNING${RESET}"
  elif have_systemctl && systemctl is-enabled --quiet "$1" 2>/dev/null; then
    printf '%b' "${RED}● STOPPED${RESET}"
  else
    printf '%b' "${YELLOW}● NOT INSTALLED${RESET}"
  fi
}

cpu_usage() {
  if command -v top >/dev/null 2>&1; then
    top -bn1 2>/dev/null | awk -F'[, ]+' '/Cpu\(s\)|%Cpu/ {for(i=1;i<=NF;i++) if($i ~ /id/) {v=$(i-1); gsub(",",".",v); printf "%d%%", 100-v; exit}}'
  fi
}
ram_usage() {
  awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {if(t>0) printf "%d%%", (t-a)*100/t; else print "N/A"}' /proc/meminfo 2>/dev/null
}
uptime_text() {
  if command -v uptime >/dev/null 2>&1; then uptime -p 2>/dev/null | sed 's/^up //'; else echo "unknown"; fi
}
network_state() {
  if command -v curl >/dev/null 2>&1 && curl -fsS --max-time 3 https://1.1.1.1 >/dev/null 2>&1; then
    printf '%b' "${GREEN}● CONNECTED${RESET}"
  else
    printf '%b' "${RED}● CHECK CONNECTION${RESET}"
  fi
}

header() {
  clear 2>/dev/null || true
  printf '%b\n' "${GRAY}HERO VPS PANEL  •  NOBITA EDITION${RESET}"
  printf '%b\n' "${WHITE}Uptime: $(uptime_text)   |   CPU: $(cpu_usage || echo N/A)   |   RAM: $(ram_usage)   |   Network: $(network_state)${RESET}"
  line
  c "$CYAN"
  cat <<'ART'
██╗  ██╗███████╗██████╗  ██████╗
██║  ██║██╔════╝██╔══██╗██╔═══██╗
███████║█████╗  ██████╔╝██║   ██║
██╔══██║██╔══╝  ██╔══██╗██║   ██║
██║  ██║███████╗██║  ██║╚██████╔╝
╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝ ╚═════╝
ART
  c "$PURPLE"
  cat <<'ART'
██╗   ██╗██████╗ ███████╗
██║   ██║██╔══██╗██╔════╝
██║   ██║██████╔╝███████╗
██║   ██║██╔═══╝ ╚════██║
╚██████╔╝██║     ███████║
 ╚═════╝ ╚═╝     ╚══════╝
ART
  c "$YELLOW"
  printf '%b\n' "                         P A N E L"
  c "$RESET"
  printf '%b\n' "${CYAN}       NOBITA EDITION  —  HERO VPS PANEL${RESET}"
  line
  printf '%b\n' "${WHITE}${BOLD}⚙ SYSTEM STATUS${RESET}"
  printf '  CPU Usage: %b%-8s%b RAM Usage: %b%-8s%b Network: %b\n' "$CYAN" "$(cpu_usage || echo N/A)" "$RESET" "$PURPLE" "$(ram_usage)" "$RESET" "$(network_state)"
  printf '  Panel Service: %b\n' "$(service_state "$PANEL_SERVICE")"
  printf '  License Service: %b\n' "$(service_state "$LICENSE_SERVICE")"
  line
  printf '%b\n' "${CYAN}${BOLD}⬢ QUICK ACTIONS${RESET}"
  printf '  %b[ I ] INSTALL %b   %b[ R ] RESTART %b   %b[ U ] UPDATE %b\n' "$GREEN" "$RESET" "$BLUE" "$RESET" "$YELLOW" "$RESET"
  printf '  %b[ S ] STOP    %b   %b[ P ] START   %b   %b[ X ] UNINSTALL %b\n' "$RED" "$RESET" "$GREEN" "$RESET" "$RED" "$RESET"
  line
  printf '%b\n' "${CYAN}${BOLD}▸ DEPLOYMENT & SERVICES${RESET}"
  printf '  ├─ [1] VPS                 ├─ [5] Themes\n'
  printf '  ├─ [2] Panel               ├─ [6] System\n'
  printf '  ├─ [3] Wings               ├─ [7] Container\n'
  printf '  └─ [8] New Module          └─ [9] Extras\n'
  printf '%b\n' "${PURPLE}${BOLD}⚙ MAINTENANCE & TOOLS${RESET}"
  printf '  ├─ [4] Toolbox             └─ [0] Shutdown Menu\n'
  line
  printf '%b\n' "${YELLOW}        ★  HERO VPS PANEL  —  NOBITA EDITION  ★${RESET}"
  line
}

need_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "This action requires root. Run: sudo bash $0"
    return 1
  fi
}

run_install() {
  need_root || return
  echo "Running installer from GitHub..."
  bash <(curl -fsSL "$INSTALL_URL") || echo "Installer failed. Check the output above."
}
restart_services() {
  need_root || return
  if ! have_systemctl; then echo "systemd is not available."; return; fi
  systemctl restart "$LICENSE_SERVICE" "$PANEL_SERVICE" 2>&1 || true
  echo "Restart command sent. Check: systemctl status $PANEL_SERVICE $LICENSE_SERVICE"
}
start_services() {
  need_root || return
  systemctl start "$LICENSE_SERVICE" "$PANEL_SERVICE" 2>&1 || true
}
stop_services() {
  need_root || return
  systemctl stop "$PANEL_SERVICE" "$LICENSE_SERVICE" 2>&1 || true
}
update_panel() {
  need_root || return
  echo "Update runs the repository installer. Existing .env files are preserved by the installer."
  read -r -p "Continue? [y/N]: " answer
  [[ "$answer" =~ ^[Yy]$ ]] || return
  run_install
}
uninstall_panel() {
  need_root || return
  echo "This removes the two systemd units and application files in $APP_DIR."
  echo "Database files, license keys, and backups may be inside this directory."
  read -r -p "Type DELETE to confirm: " answer
  [[ "$answer" == "DELETE" ]] || { echo "Cancelled."; return; }
  systemctl disable --now "$PANEL_SERVICE" "$LICENSE_SERVICE" 2>/dev/null || true
  rm -f "/etc/systemd/system/$PANEL_SERVICE.service" "/etc/systemd/system/$LICENSE_SERVICE.service"
  systemctl daemon-reload
  rm -rf "$APP_DIR"
  echo "HERO CLOUD application files and services removed."
}
panel_info() {
  echo "Panel directory: $APP_DIR/panel"
  echo "Panel URL (if configured): http://YOUR_SERVER_IP:8080"
  echo "Status: systemctl status $PANEL_SERVICE"
}
system_info() {
  echo "Hostname: $(hostname)"
  echo "OS: $(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}")"
  echo "Kernel: $(uname -r)"
  echo "Uptime: $(uptime_text)"
  df -h / 2>/dev/null | awk 'NR==1 || NR==2'
}
toolbox() {
  echo "Useful commands:"
  echo "  systemctl status hero-cloud-v1 cute-boy"
  echo "  journalctl -u hero-cloud-v1 -f"
  echo "  journalctl -u cute-boy -f"
}
shutdown_menu() {
  echo "Choose: [1] Exit this menu  [2] Reboot server  [3] Power off server"
  read -r -p "Choice: " answer
  case "$answer" in
    1) return ;;
    2) need_root && read -r -p "Reboot VPS? [y/N]: " ok && [[ "$ok" =~ ^[Yy]$ ]] && reboot ;;
    3) need_root && read -r -p "Power off VPS? [y/N]: " ok && [[ "$ok" =~ ^[Yy]$ ]] && poweroff ;;
    *) echo "Cancelled." ;;
  esac
}

while true; do
  header
  printf '%b' "${CYAN}${BOLD}➜ Enter Option (0-9 / I,R,U,S,P,X / Q): ${RESET}"
  read -r choice || exit 0
  case "${choice,,}" in
    i) run_install ;;
    r) restart_services ;;
    u) update_panel ;;
    s) stop_services ;;
    p) start_services ;;
    x) uninstall_panel ;;
    1) system_info ;;
    2) panel_info ;;
    3) echo "Wings module is not configured in this release." ;;
    4) toolbox ;;
    5) echo "Themes: default neon theme is active." ;;
    6) system_info ;;
    7) echo "Container module is not configured in this release." ;;
    8) echo "New Module: no additional module configured." ;;
    9) toolbox ;;
    0) shutdown_menu ;;
    q) exit 0 ;;
    *) echo "Invalid option." ;;
  esac
  echo
  read -r -p "Press Enter to return to dashboard..." _
done
