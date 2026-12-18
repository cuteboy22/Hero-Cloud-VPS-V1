#!/usr/bin/env bash
# HERO CLOUD VPS V1 - safe bootstrap installer
set -Eeuo pipefail

REPO="https://github.com/cuteboy22/Hero-Cloud-VPS-V1"
RAW="https://raw.githubusercontent.com/cuteboy22/Hero-Cloud-VPS-V1/main"
APP_DIR="/opt/hero-cloud-v1"
WORK_DIR="/tmp/hero-cloud-v1-install"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log()  { echo -e "${GREEN}[HERO CLOUD]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARNING]${NC} $*"; }
die()  { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

[[ "${EUID}" -eq 0 ]] || die "Run as root: sudo bash install.sh"
command -v apt-get >/dev/null 2>&1 || die "This installer supports Debian 12/13 and Ubuntu 22.04/24.04 only."

. /etc/os-release
case "${ID:-}" in
  debian|ubuntu) ;;
  *) die "Unsupported OS: ${PRETTY_NAME:-unknown}. Debian/Ubuntu required." ;;
esac

log "Installing required download and archive tools..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl unzip

log "Preparing installation directories..."
install -d -m 0755 "$APP_DIR" "$WORK_DIR"
cd "$WORK_DIR"

download() {
  local url="$1" output="$2"
  curl --fail --location --silent --show-error \
       --retry 3 --connect-timeout 15 "$url" -o "$output"
  [[ -s "$output" ]] || die "Download failed or empty file: $output"
  unzip -tq "$output" >/dev/null || die "Invalid ZIP archive: $output"
}

log "Downloading HERO CLOUD panel archive..."
download "$RAW/HERO%20CLOUD%20V1.zip" "hero-cloud-panel.zip"

log "Downloading CUTE BOY license-server archive..."
download "$RAW/CUTE%20BOY.zip" "cute-boy-license.zip"

log "Extracting project files..."
install -d "$APP_DIR/panel" "$APP_DIR/license"
unzip -oq "hero-cloud-panel.zip" -d "$APP_DIR/panel"
unzip -oq "cute-boy-license.zip" -d "$APP_DIR/license"
cp -f "hero-cloud-panel.zip" "cute-boy-license.zip" "$APP_DIR/"

# Show discovered project entry points without executing unknown code as root.
log "Scanning extracted files for supported setup manifests..."
find "$APP_DIR/panel" "$APP_DIR/license" -maxdepth 4 -type f \
  \( -name 'install.sh' -o -name 'package.json' -o -name 'requirements.txt' \
     -o -name 'pyproject.toml' -o -name 'composer.json' -o -name 'Dockerfile' \
     -o -name '*.service' -o -name 'README*' \) -print \
  | sort | tee "$APP_DIR/DISCOVERED_FILES.txt" || true

cat > "$APP_DIR/INSTALL_STATUS.txt" <<EOF
HERO CLOUD VPS V1 bootstrap completed.
Repository: $REPO
Panel archive: $APP_DIR/panel
License archive: $APP_DIR/license

The ZIP files were downloaded, validated, and extracted.
Application startup commands and systemd units were NOT guessed or executed.
Review DISCOVERED_FILES.txt and the project documentation, then configure
the actual app entry points and service units before exposing port 8080.
EOF

log "Bootstrap completed. Files extracted to: $APP_DIR"
warn "The archives' internal startup commands are not yet configured."
warn "No systemd services were created and no unknown project scripts were run."
echo
echo "Next: inspect $APP_DIR/DISCOVERED_FILES.txt and the extracted README files."
echo "Panel URL will be http://YOUR_SERVER_IP:8080 only after the panel is configured."
