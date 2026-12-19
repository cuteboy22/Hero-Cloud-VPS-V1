<div align="center">

# 🦸 Hero VPS Panel

### Hero Cloud V1 — Web-based VM Management Panel

Create, control and monitor your virtual machines from the browser.
One command installs everything automatically.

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
- ⚡ **One-command installer** — `install.sh` installs everything automatically (Node.js, QEMU/KVM, panel, auto-start service, firewall port)

---

## 🚀 Quick Start

Works on Ubuntu / Debian (run as root). No menu, no questions — it installs by itself.

```bash
# Put install.sh and hero-cloud-v1.zip in the same folder, then:
cd /root          # the folder that contains both files
sudo bash install.sh

# Or run straight from GitHub (the zip is downloaded automatically
# from the same repo, so hero-cloud-v1.zip must be in the repo root):
bash <(curl -fsSL https://raw.githubusercontent.com/cuteboy22/Hero-Cloud-VPS-V1/main/install.sh)
```

The installer automatically:

1. Installs the required packages and QEMU/KVM
2. Installs Node.js 20 (if missing or older)
3. Copies the panel to `/opt/hero-cloud-v1` and runs `npm install`
4. Creates the `hero-cloud` service (starts on boot, restarts if it crashes)
5. Opens port `8080` in the firewall (ufw / firewalld / iptables)
6. Checks that the panel really responds, and prints the URL

When it finishes, open:

```
http://YOUR-SERVER-IP:8080
```

> 🔑 **Default login:** `admin` / `admin`
> **Change this password immediately after your first login.**

**Update / reinstall:** run `sudo bash install.sh` again (your `.env` settings are kept).
**Remove:** `sudo bash install.sh uninstall` (VM data in `~/.hkvm` and `~/vms` is not deleted).

**Useful commands**

```bash
systemctl status hero-cloud      # is it running?
systemctl restart hero-cloud     # restart
journalctl -u hero-cloud -f      # live logs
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
install.sh              Automatic installer
hero-cloud-v1.zip       The panel
├─ app.js               Server and API
├─ views/
│  ├─ admin/            Admin pages
│  └─ users/            User pages
├─ public/              CSS and images
└─ .env                 Settings
```

---

## 🩺 Troubleshooting

| Problem | Fix |
|---------|-----|
| **"This site can't be reached" / `ERR_CONNECTION_REFUSED`** | 1) Run `systemctl status hero-cloud` — it must say *active (running)*. 2) If not, run `journalctl -u hero-cloud -e` to see the error. 3) If it is running, open TCP port `8080` in your hosting provider's firewall / security group. |
| Zip not found | `cd` into the folder that contains `hero-cloud-v1.zip` and run `sudo bash install.sh` there (or upload the zip to the GitHub repo root, so the installer can download it) |
| Port already in use | Change `PORT` in `/opt/hero-cloud-v1/.env`, then `systemctl restart hero-cloud` |
| VMs will not start | Run `egrep -c '(vmx|svm)' /proc/cpuinfo` — it must be above 0 (virtualization enabled) |

---

## 📜 License

MIT © 2026 HopingBoyz

<div align="center">

**Made with ❤️ — Hero VPS Panel**

</div>
