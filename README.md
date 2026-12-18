<div align="center">

# 🦸 Hero VPS Panel

### Hero Cloud V1 — Web-based VM Management Panel

Create, control and monitor your virtual machines from the browser.
One menu-driven installer sets up everything.

![Version](https://img.shields.io/badge/version-V1-6366F1?style=for-the-badge)
![Node](https://img.shields.io/badge/Node.js-18%2B-43853D?style=for-the-badge&logo=node.js&logoColor=white)
![QEMU/KVM](https://img.shields.io/badge/QEMU%2FKVM-powered-FF6600?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-22C55E?style=for-the-badge)

</div>

---

## ✨ Features

- 🖥️ **VM management** — create, edit, start, stop and delete virtual machines (QEMU/KVM)
- 🧑‍💻 **Web console** — open a VM console right in the browser
- 🔐 **SSH terminal** — built-in web SSH terminal (xterm.js) for admins and users
- 👥 **Users & roles** — admin and normal-user panels, each user sees only their own VMs
- 📦 **OS templates** — add and manage OS templates for quick deployments
- ⚙️ **Live settings** — change site name, logo and panel title from the Settings page
- 🌗 **Clean dark UI** — responsive admin and user dashboards
- 🧰 **Menu installer** — one `install.sh` with Install / Start / Stop / Restart / Reinstall / Uninstall for every module

---

## 🚀 Quick Start

Works on Ubuntu / Debian (run as root).

```bash
# 1. Put these two files in the same folder
#    install.sh
#    hero-cloud-v1.zip

# 2. Run the installer
sudo bash install.sh

# 3. Choose  [2] Panel  →  [1] Install
```

When the install finishes, open:

```
http://YOUR-SERVER-IP:8080
```

> 🔑 **Default login:** `admin` / `admin`
> **Change this password immediately after your first login.**

---

## 🧭 Installer Menu

```
DEPLOYMENT & SERVICES            MAINTENANCE & TOOLS
 [1] VPS        [5] Themes        [4] Toolbox
 [2] Panel      [6] System        [9] Extras
 [3] Wings      [7] Container
 [8] New Module                   [0] SHUTDOWN SYSTEM
```

Every button opens the same sub-menu:

| Option | What it does |
|:------:|--------------|
| `1` | **Install** |
| `2` | **Start** |
| `3` | **Stop** |
| `4` | **Restart** |
| `5` | **Reinstall** (uninstall, then install again) |
| `6` | **Uninstall** (asks for confirmation first) |
| `0` | Back |

### What each module does

| Module | Action |
|--------|--------|
| **VPS** | Installs and manages QEMU/KVM (`libvirtd`) |
| **Panel** | Installs Hero Cloud V1 to `/opt/hero-cloud-v1` and runs it as the `hero-cloud` systemd service |
| **Container** | Installs and manages Docker |
| **Toolbox** | Installs useful tools: curl, wget, git, htop, tmux, ufw and more |
| **System** | Updates packages, reboot, poweroff |
| **Wings / Themes / New Module / Extras** | Plug-in slots — see below |

### ➕ Adding your own module

Wings, Themes, New Module and Extras read their commands from a script you provide.
Create `modules/<name>.sh` next to `install.sh`:

```
modules/wings.sh        modules/themes.sh
modules/newmodule.sh    modules/extras.sh
```

Each script receives one argument: `install`, `start`, `stop`, `restart` or `uninstall`.

```bash
#!/usr/bin/env bash
case "$1" in
  install)   echo "installing..." ;;
  start)     systemctl start myservice ;;
  stop)      systemctl stop myservice ;;
  restart)   systemctl restart myservice ;;
  uninstall) echo "removing..." ;;
esac
```

---

## 🛠️ Manual Setup (without the installer)

```bash
unzip hero-cloud-v1.zip -d hero-cloud-v1
cd hero-cloud-v1
npm install
node app.js
```

Requirements: **Node.js 18+**, npm, build tools (for `sqlite3`), and **QEMU/KVM** on the host to run VMs.

---

## ⚙️ Configuration

Edit the `.env` file in the panel folder:

| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | `8080` | Port the panel listens on |
| `PANEL_NAME` | `Hero Cloud V1` | Name shown in the UI |
| `SESSION_SECRET` | *(sample value)* | **Change this to a long random string** |
| `SESSION_TIMEOUT` | `24` | Session length in hours |
| `DEFAULT_SSH_PORT` | `22` | Default SSH port |

Panel data is stored in `~/.hkvm/hkvm.db` (or the folder set in `HKVM_DATA_DIR`).

---

## 🔒 Security Checklist

- [ ] Change the default `admin` password
- [ ] Set a strong, random `SESSION_SECRET`
- [ ] Put the panel behind HTTPS (Nginx / Caddy reverse proxy)
- [ ] Open only the ports you need (`ufw` is in the Toolbox)
- [ ] Never share your `.env` file

---

## 📁 Project Structure

```
install.sh              Menu installer
hero-cloud-v1.zip       The panel
├─ app.js               Server and API
├─ views/
│  ├─ admin/            Admin pages
│  └─ users/            User pages
├─ public/              CSS and images
└─ .env                 Settings
modules/                Your own module scripts (optional)
```

---

## 🩺 Troubleshooting

| Problem | Fix |
|---------|-----|
| `Zip nahi mili` / zip not found | Keep `hero-cloud-v1.zip` in the same folder as `install.sh` |
| Panel does not open | `systemctl status hero-cloud` and `journalctl -u hero-cloud -e` |
| Port already in use | Change `PORT` in `.env`, then Panel → Restart |
| VMs will not start | Run `egrep -c '(vmx|svm)' /proc/cpuinfo` — it must be above 0 (virtualization enabled) |

---

## 📜 License

MIT © 2026 HopingBoyz

<div align="center">

**Made with ❤️ — Hero VPS Panel**

</div>
