#!/usr/bin/env bash
# ============================================================
#  HERO VPS PANEL - install.sh
#  Har button ke andar: Install / Start / Stop / Restart /
#  Reinstall / Uninstall
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------- Settings (zarurat ho to yahan badlo) ----------
PANEL_ZIP="${PANEL_ZIP:-$SCRIPT_DIR/hero-cloud-v1.zip}"   # Hero Cloud V1 panel ki zip
PANEL_DIR="/opt/hero-cloud-v1"
PANEL_SERVICE="hero-cloud"
MODULES_DIR="$SCRIPT_DIR/modules"   # Wings/Themes/Extras/New Module ke liye: modules/<naam>.sh

# ---------- Colors ----------
C0=$'\e[0m'; B=$'\e[1m'; DIM=$'\e[2m'
CY=$'\e[96m'; PU=$'\e[95m'; YE=$'\e[93m'; GR=$'\e[92m'; RD=$'\e[91m'; WH=$'\e[97m'

# ---------- Helpers ----------
need_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "${RD}Root se chalao:${C0} sudo bash install.sh"; exit 1
  fi
}
pause()   { echo; read -rp "${DIM}Enter dabao wapas jaane ke liye...${C0} " _; }
confirm() { [ "$FORCE" = 1 ] && return 0; read -rp "${YE}$1 (y/N): ${C0}" a; [[ "$a" =~ ^[Yy]$ ]]; }
ok()      { echo "${GR}✔ $*${C0}"; }
err()     { echo "${RD}✘ $*${C0}"; }
info()    { echo "${CY}➜ $*${C0}"; }
line()    { printf '%s\n' "${DIM}────────────────────────────────────────────────────────${C0}"; }

apt_install() { DEBIAN_FRONTEND=noninteractive apt-get update -y && DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"; }
apt_remove()  { DEBIAN_FRONTEND=noninteractive apt-get purge -y "$@" && apt-get autoremove -y; }

svc() { # svc <action> <service>
  if systemctl list-unit-files "$2.service" 2>/dev/null | grep -q "$2.service"; then
    systemctl "$1" "$2" && ok "$2: $1 ho gaya" || err "$2: $1 fail hua"
  else
    err "Service '$2' mili nahi - pehle Install karo."
  fi
}

# ---------- Header ----------
sys_stats() {
  HOST=$(hostname)
  UP=$(uptime -p 2>/dev/null | sed 's/^up //')
  DISK=$(df -P / | awk 'NR==2{print $5}')
  RAM=$(free | awk '/Mem:/{printf "%d", $3*100/$2}')
  CPU=$(awk '/^cpu /{u=$2+$4; t=$2+$4+$5; printf "%d", (t? u*100/t : 0)}' /proc/stat)
  if ping -c1 -W1 1.1.1.1 >/dev/null 2>&1; then NET="${GR}● CONNECTED${C0}"; else NET="${RD}● OFFLINE${C0}"; fi
}

banner() {
  clear
  sys_stats
  echo " ${CY}▣ ${HOST}${C0}  ${PU}◷ ${UP}${C0}  ${GR}⛁ ${DISK}${C0}  ${CY}RAM ${RAM}%${C0}"
  echo
  echo "${CY}█   █ █████ ████  █████${C0}  ${PU}█   █ ████  █████${C0}"
  echo "${CY}█   █ █     █   █ █   █${C0}  ${PU}█   █ █   █ █${C0}"
  echo "${CY}█████ ████  ████  █   █${C0}  ${PU}█   █ ████  █████${C0}"
  echo "${YE}█   █ █     █  █  █   █${C0}  ${YE} █ █  █         █${C0}"
  echo "${YE}█   █ █████ █   █ █████${C0}  ${YE}  █   █     █████${C0}"
  echo
  echo "${CY}████  █████ █   █ █████ █${C0}"
  echo "${CY}█   █ █   █ ██  █ █     █${C0}"
  echo "${PU}████  █████ █ █ █ ████  █${C0}"
  echo "${YE}█     █   █ █  ██ █     █${C0}"
  echo "${YE}█     █   █ █   █ █████ █████${C0}"
  echo "   ${DIM}HERO VPS PANEL — NEXT GEN${C0}"
  line
}

# ============================================================
#  MODULES  (har module ke 6 actions)
# ============================================================

# ----- 1) VPS  (QEMU/KVM) -----
vps_install()   { info "QEMU/KVM install ho raha hai..."; apt_install qemu-kvm qemu-utils libvirt-daemon-system bridge-utils cloud-image-utils && systemctl enable --now libvirtd && ok "VPS engine install ho gaya"; }
vps_start()     { svc start libvirtd; }
vps_stop()      { svc stop libvirtd; }
vps_restart()   { svc restart libvirtd; }
vps_uninstall() { confirm "QEMU/KVM hata dein?" && { systemctl disable --now libvirtd 2>/dev/null; apt_remove qemu-kvm qemu-utils libvirt-daemon-system && ok "VPS engine hat gaya"; }; }

# ----- 2) Panel  (Hero Cloud V1) -----
panel_install() {
  [ -f "$PANEL_ZIP" ] || { err "Zip nahi mili: $PANEL_ZIP  (hero-cloud-v1.zip ko install.sh ke saath rakho)"; return 1; }
  info "Hero Cloud V1 install ho raha hai..."
  apt_install unzip curl nodejs npm build-essential python3 || return 1
  mkdir -p "$PANEL_DIR" && unzip -qo "$PANEL_ZIP" -d "$PANEL_DIR" || return 1
  (cd "$PANEL_DIR" && npm install --omit=dev) || return 1
  cat > /etc/systemd/system/$PANEL_SERVICE.service <<EOF
[Unit]
Description=Hero Cloud V1 Panel
After=network.target

[Service]
WorkingDirectory=$PANEL_DIR
ExecStart=$(command -v node) app.js
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload && systemctl enable --now $PANEL_SERVICE && ok "Panel chalu ho gaya (folder: $PANEL_DIR)"
}
panel_start()     { svc start $PANEL_SERVICE; }
panel_stop()      { svc stop $PANEL_SERVICE; }
panel_restart()   { svc restart $PANEL_SERVICE; }
panel_uninstall() {
  confirm "Panel aur uska folder ($PANEL_DIR) delete kar dein?" || return
  systemctl disable --now $PANEL_SERVICE 2>/dev/null
  rm -f /etc/systemd/system/$PANEL_SERVICE.service; systemctl daemon-reload
  rm -rf "$PANEL_DIR" && ok "Panel hat gaya"
}

# ----- 7) Container  (Docker) -----
container_install()   { info "Docker install ho raha hai..."; apt_install docker.io && systemctl enable --now docker && ok "Docker install ho gaya"; }
container_start()     { svc start docker; }
container_stop()      { svc stop docker; }
container_restart()   { svc restart docker; }
container_uninstall() { confirm "Docker hata dein?" && { systemctl disable --now docker 2>/dev/null; apt_remove docker.io && ok "Docker hat gaya"; }; }

# ----- 4) Toolbox -----
toolbox_install()   { info "Zaruri tools install ho rahe hain..."; apt_install curl wget git htop nano unzip zip tmux net-tools ufw && ok "Toolbox install ho gaya"; }
toolbox_start()     { err "Toolbox me Start nahi hota (ye sirf tools ka set hai)."; }
toolbox_stop()      { err "Toolbox me Stop nahi hota (ye sirf tools ka set hai)."; }
toolbox_restart()   { err "Toolbox me Restart nahi hota (ye sirf tools ka set hai)."; }
toolbox_uninstall() { confirm "htop, tmux, ufw wagairah hata dein?" && { apt_remove htop tmux net-tools ufw && ok "Toolbox hat gaya"; }; }

# ----- 6) System -----
system_install()   { info "System update ho raha hai..."; apt-get update -y && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && ok "System update ho gaya"; }
system_start()     { err "System me Start nahi hota (system pehle se chal raha hai)."; }
system_stop()      { confirm "System poora band (poweroff) kar dein?" && poweroff; }
system_restart()   { confirm "System reboot kar dein?" && reboot; }
system_uninstall() { err "System ko Uninstall nahi kiya ja sakta."; }
system_reinstall() { info "Zaruri packages repair ho rahe hain..."; apt-get update -y && apt-get install --reinstall -y ca-certificates curl && dpkg --configure -a && ok "System repair ho gaya"; }

# ----- Modules jinke commands aap apni file me dalte ho: modules/<naam>.sh -----
#   Wings (3), Themes (5), New Module (8), Extras (9)
#   modules/wings.sh me ek hi script rakho jo argument leti ho:
#   install | start | stop | restart | uninstall
ext_module() { # ext_module <naam> <action>
  local f="$MODULES_DIR/$1.sh"
  if [ -f "$f" ]; then
    bash "$f" "$2"
  else
    err "'$1' abhi set nahi hai."
    echo "   Ye file banao: ${YE}$f${C0}"
    echo "   Usme install | start | stop | restart | uninstall ke commands likho."
  fi
}

# ============================================================
#  Generic action runner
# ============================================================
run_action() { # run_action <module> <action>
  local m="$1" a="$2"
  case "$m" in
    wings|themes|newmodule|extras)
      if [ "$a" = "reinstall" ]; then ext_module "$m" uninstall; ext_module "$m" install
      else ext_module "$m" "$a"; fi ;;
    *)
      if [ "$a" = "reinstall" ]; then
        if declare -F "${m}_reinstall" >/dev/null; then "${m}_reinstall"
        else
          confirm "Reinstall: pehle uninstall phir install hoga. Aage badhein?" || return
          FORCE=1 "${m}_uninstall"; "${m}_install"
        fi
      else
        "${m}_${a}"
      fi ;;
  esac
}

submenu() { # submenu <module> <Title>
  local m="$1" t="$2" c
  while true; do
    banner
    echo "${CY}${B}▣ ${t}${C0}"
    echo "${WH}├─ [1]${C0} ${GR}Install${C0}"
    echo "${WH}├─ [2]${C0} ${GR}Start${C0}"
    echo "${WH}├─ [3]${C0} ${GR}Stop${C0}"
    echo "${WH}├─ [4]${C0} ${GR}Restart${C0}"
    echo "${WH}├─ [5]${C0} ${GR}Reinstall${C0}"
    echo "${WH}├─ [6]${C0} ${GR}Uninstall${C0}"
    echo "${WH}└─ [0]${C0} ${YE}Back${C0}"
    line
    read -rp "${CY}${B}➤ Enter Option${C0} (0-6): " c
    case "$c" in
      1) run_action "$m" install;   pause ;;
      2) run_action "$m" start;     pause ;;
      3) run_action "$m" stop;      pause ;;
      4) run_action "$m" restart;   pause ;;
      5) run_action "$m" reinstall; pause ;;
      6) run_action "$m" uninstall; pause ;;
      0) return ;;
      *) err "Galat option"; sleep 1 ;;
    esac
  done
}

# ============================================================
#  Main menu
# ============================================================
main_menu() {
  while true; do
    banner
    echo "${B}◉ SYSTEM STATUS${C0}"
    echo "  ${DIM}CPU Usage:${C0} ${CY}${B}${CPU}%${C0}    ${DIM}RAM Usage:${C0} ${PU}${B}${RAM}%${C0}    ${DIM}Network:${C0} ${NET}"
    echo
    echo "${CY}${B}▰ DEPLOYMENT & SERVICES${C0}"
    echo "${WH}├─ [1]${C0} ${GR}VPS${C0}           ${WH}├─ [5]${C0} ${GR}Themes${C0}"
    echo "${WH}├─ [2]${C0} ${GR}Panel${C0}         ${WH}├─ [6]${C0} ${GR}System${C0}"
    echo "${WH}├─ [3]${C0} ${GR}Wings${C0}         ${WH}├─ [7]${C0} ${GR}Container${C0}"
    echo "${WH}└─ [8]${C0} ${GR}${B}New Module${C0}"
    echo
    echo "${PU}${B}⚙ MAINTENANCE & TOOLS${C0}"
    echo "${WH}├─ [4]${C0} ${GR}Toolbox${C0}"
    echo "${WH}└─ [9]${C0} ${GR}Extras${C0}"
    echo
    echo "${WH}[0]${C0} ${RD}${B}SHUTDOWN SYSTEM${C0}"
    line
    read -rp "${CY}${B}➤ Enter Option${C0} (0-9): " opt
    case "$opt" in
      1) submenu vps "VPS" ;;
      2) submenu panel "Panel (Hero Cloud V1)" ;;
      3) submenu wings "Wings" ;;
      4) submenu toolbox "Toolbox" ;;
      5) submenu themes "Themes" ;;
      6) submenu system "System" ;;
      7) submenu container "Container" ;;
      8) submenu newmodule "New Module" ;;
      9) submenu extras "Extras" ;;
      0) confirm "Sach me system SHUTDOWN karna hai?" && { echo "Band ho raha hai..."; poweroff; } ;;
      *) err "Galat option"; sleep 1 ;;
    esac
  done
}

need_root
main_menu
