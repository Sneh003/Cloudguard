#!/usr/bin/env bash
###############################################################################
# CloudGuard - Installer
#
# Installs CloudGuard to /opt/cloudguard, sets up directories, permissions,
# and (optionally) a systemd timer for scheduled hardening audits.
###############################################################################

set -euo pipefail

INSTALL_DIR="/opt/cloudguard"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "[FAIL] install.sh must be run as root (sudo ./install.sh)." >&2
    exit 1
fi

echo "==> Installing CloudGuard to ${INSTALL_DIR}"

mkdir -p "$INSTALL_DIR"
cp -r "${SCRIPT_DIR}/." "$INSTALL_DIR/"

# Clean up any dev artifacts that shouldn't be copied to production install
rm -rf "${INSTALL_DIR}/.git" "${INSTALL_DIR}/tests/__pycache__" 2>/dev/null || true

mkdir -p "${INSTALL_DIR}/logs" "${INSTALL_DIR}/backups" "${INSTALL_DIR}/logs/reports"

chmod +x "${INSTALL_DIR}/cloudguard.sh"
chmod +x "${INSTALL_DIR}/uninstall.sh"
chmod +x "${INSTALL_DIR}"/modules/*.sh
chmod +x "${INSTALL_DIR}"/tests/*.sh 2>/dev/null || true

# Symlink into PATH for convenience: `cloudguard --all` from anywhere
ln -sf "${INSTALL_DIR}/cloudguard.sh" /usr/local/bin/cloudguard

echo "[ OK ]  CloudGuard installed successfully."
echo "[ OK ]  Run 'cloudguard --help' or '${INSTALL_DIR}/cloudguard.sh --help' to get started."
echo

read -r -p "Install a weekly systemd timer to run 'cloudguard --audit --report' automatically? [y/N]: " answer
case "$answer" in
    [yY][eE][sS]|[yY])
        cat > /etc/systemd/system/cloudguard-audit.service <<EOF
[Unit]
Description=CloudGuard weekly security audit

[Service]
Type=oneshot
ExecStart=${INSTALL_DIR}/cloudguard.sh --audit --report --silent
EOF

        cat > /etc/systemd/system/cloudguard-audit.timer <<EOF
[Unit]
Description=Run CloudGuard security audit weekly

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target
EOF

        systemctl daemon-reload
        systemctl enable --now cloudguard-audit.timer
        echo "[ OK ]  Weekly audit timer installed and enabled (cloudguard-audit.timer)."
        ;;
    *)
        echo "[INFO]  Skipped scheduled timer setup. You can run modules manually at any time."
        ;;
esac

echo
echo "Installation complete. See ${INSTALL_DIR}/docs/usage.md for usage examples."
