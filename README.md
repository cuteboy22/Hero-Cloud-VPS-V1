# 🚀 HERO CLOUD VPS V1

A VPS Management Panel with an integrated **CUTE BOY License Server**.

## 📦 Project Files

-   `HERO CLOUD V1.zip` -- Main VPS Panel
-   `CUTE BOY.zip` -- License Server
-   `install.sh` -- One-Click Installer

## 💻 Requirements

-   Debian 12 / 13
-   Ubuntu 22.04 / 24.04
-   Root access
-   Internet connection

## ⚙️ Installation

Upload all three files into the same directory on your VPS.

Run:

``` bash
chmod +x install.sh
bash install.sh
```

## 🌐 Panel

Open the panel in your browser:

``` text
http://YOUR_SERVER_IP:8080
```

## 🔧 Services

### Check status

``` bash
systemctl status hero-cloud-v1
systemctl status cute-boy
```

### Restart

``` bash
systemctl restart hero-cloud-v1 cute-boy
```

### View logs

``` bash
journalctl -u hero-cloud-v1 -f
journalctl -u cute-boy -f
```

## 🔐 Security

-   Keep private license keys secure.
-   Never upload private signing keys to a public repository.
-   Change default admin credentials.
-   Use HTTPS before exposing the panel publicly.

------------------------------------------------------------------------

© HERO CLOUD

Powered by **HERO CLOUD V1 & CUTE BOY**
