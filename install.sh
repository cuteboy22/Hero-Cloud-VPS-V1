#!/usr/bin/env bash
set -Eeuo pipefail

APP_ROOT="/opt/hero-cloud-v1"
PANEL_DIR="$APP_ROOT/panel"
LICENSE_DIR="$APP_ROOT/license/Cute Boy"
NODE_MAJOR_REQUIRED=20

log(){ echo "[HERO CLOUD] $*"; }
warn(){ echo "[WARNING] $*" >&2; }
die(){ echo "[ERROR] $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Run as root: sudo bash install.sh"
command -v apt-get >/dev/null || die "Debian/Ubuntu with apt-get is required."
[[ -f "$PANEL_DIR/package.json" ]] || die "Panel not found at $PANEL_DIR. Run the repository bootstrap download first."
[[ -f "$LICENSE_DIR/package.json" ]] || die "CUTE BOY license server not found at $LICENSE_DIR."

. /etc/os-release
case "${ID:-}" in debian|ubuntu) ;; *) die "Unsupported OS: ${PRETTY_NAME:-unknown}";; esac

export DEBIAN_FRONTEND=noninteractive
log "Installing system dependencies..."
apt-get update -y
apt-get install -y ca-certificates curl openssl build-essential python3 make g++

# Use NodeSource Node 20 only if node is missing or too old.
if ! command -v node >/dev/null 2>&1 || [[ "$(node -p 'Number(process.versions.node.split(".")[0])')" -lt "$NODE_MAJOR_REQUIRED" ]]; then
  log "Installing Node.js 20..."
  curl -fsSL https://deb.nodesource.com/setup_20.x -o /tmp/nodesource_setup.sh
  bash /tmp/nodesource_setup.sh
  apt-get install -y nodejs
fi

NODE_VERSION="$(node -p 'process.versions.node')"
log "Using Node.js $NODE_VERSION and npm $(npm --version)"

# Preserve existing .env files; create only if absent.
if [[ ! -f "$LICENSE_DIR/.env" ]]; then
  JWT_SECRET="$(openssl rand -hex 48)"
  DB_ENCRYPTION_KEY="$(openssl rand -hex 32)"
  cat > "$LICENSE_DIR/.env" <<EOF
LICENSE_SERVER_PORT=7000
DATABASE_PATH=./licenses.db
LICENSE_VALIDITY_DAYS=365
LICENSE_REVALIDATION_INTERVAL=300
LICENSE_HARDWARE_BINDING=true
JWT_SECRET=$JWT_SECRET
JWT_EXPIRY=7d
LICENSE_DB_ENCRYPTION_KEY=$DB_ENCRYPTION_KEY
DEBUG=false
EOF
  chmod 600 "$LICENSE_DIR/.env"
  warn "Generated license-server secrets in $LICENSE_DIR/.env; keep this file private."
else
  chmod 600 "$LICENSE_DIR/.env"
  log "Keeping existing license-server .env"
fi

# Install production dependencies in each project directory.
for dir in "$LICENSE_DIR" "$PANEL_DIR"; do
  log "Installing npm dependencies in $dir"
  cd "$dir"
  npm install --omit=dev --no-audit --no-fund
done

# Ensure expected entry points exist before registering services.
[[ -f "$PANEL_DIR/app.js" ]] || die "Panel entry point app.js is missing."
[[ -f "$LICENSE_DIR/server.js" ]] || die "License entry point server.js is missing."

# Do not overwrite existing custom service units without backing them up.
for svc in hero-cloud-v1 cute-boy; do
  if [[ -f "/etc/systemd/system/$svc.service" ]]; then
    cp -a "/etc/systemd/system/$svc.service" "/etc/systemd/system/$svc.service.backup.$(date +%Y%m%d%H%M%S)"
    warn "Backed up existing $svc.service"
  fi
done

cat > /etc/systemd/system/cute-boy.service <<EOF
[Unit]
Description=HERO CLOUD CUTE BOY License Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$LICENSE_DIR
Environment=NODE_ENV=production
EnvironmentFile=-$LICENSE_DIR/.env
ExecStart=/usr/bin/node $LICENSE_DIR/server.js
Restart=on-failure
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/hero-cloud-v1.service <<EOF
[Unit]
Description=HERO CLOUD VPS V1 Panel
After=network-online.target cute-boy.service
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$PANEL_DIR
Environment=NODE_ENV=production
Environment=LICENSE_SERVER_URL=http://127.0.0.1:7000
ExecStart=/usr/bin/node $PANEL_DIR/app.js
Restart=on-failure
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable cute-boy hero-cloud-v1
systemctl restart cute-boy
sleep 2
systemctl restart hero-cloud-v1
sleep 2

echo
log "Service status:"
systemctl --no-pager --full status cute-boy || true
systemctl --no-pager --full status hero-cloud-v1 || true
echo
log "Recent logs (if a service failed):"
journalctl -u cute-boy -n 30 --no-pager || true
journalctl -u hero-cloud-v1 -n 30 --no-pager || true

echo
log "Installation commands:"
echo "  systemctl status hero-cloud-v1 cute-boy"
echo "  journalctl -u hero-cloud-v1 -f"
echo "  journalctl -u cute-boy -f"
echo
warn "The license service documentation says port 7000. The panel port must be confirmed from app.js; verify whether it listens on 8080."
warn "Change the documented default admin password immediately after first login."
