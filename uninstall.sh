#!/usr/bin/env bash
###############################################################################
# CloudGuard - Uninstaller
#
# Removes CloudGuard's installed files, symlink, and scheduled timer.
# Does NOT revert system hardening changes (firewall rules, sshd config,
# fail2ban, etc.) - those are intentional security improvements. Backups of
# original configuration files remain in /opt/cloudguard/backups unless you
# choose to remove them below.
###############################################################################

set -uo pipefail

INSTALL_DIR="/opt/cloudguard"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "[FAIL] uninstall.sh must be run as root (sudo ./uninstall.sh)." >&2
    exit 1
fi

echo "==> Uninstalling CloudGuard"

# --- Remove scheduled timer, if present -------------------------------------
if systemctl list-unit-files 2>/dev/null | grep -q "cloudguard-audit.timer"; then
    systemctl disable --now cloudguard-audit.timer 2>/dev/null || true
    rm -f /etc/systemd/system/cloudguard-audit.timer /etc/systemd/system/cloudguard-audit.service
    systemctl daemon-reload
    echo "[ OK ]  Removed scheduled audit timer."
fi

# --- Remove PATH symlink -----------------------------------------------------
if [[ -L /usr/local/bin/cloudguard ]]; then
    rm -f /usr/local/bin/cloudguard
    echo "[ OK ]  Removed /usr/local/bin/cloudguard symlink."
fi

# --- Ask about backups before deleting ---------------------------------------
if [[ -d "${INSTALL_DIR}/backups" ]] && [[ -n "$(ls -A "${INSTALL_DIR}/backups" 2>/dev/null)" ]]; then
    read -r -p "Configuration backups exist in ${INSTALL_DIR}/backups. Keep them? [Y/n]: " keep_backups
    case "$keep_backups" in
        [nN][oO]|[nN])
            echo "[INFO]  Backups will be deleted along with the rest of the install."
            ;;
        *)
            cp -r "${INSTALL_DIR}/backups" "/root/cloudguard_backups_$(date +%Y%m%d_%H%M%S)"
            echo "[ OK ]  Backups preserved at /root/cloudguard_backups_*."
            ;;
    esac
fi

# --- Remove installation directory -------------------------------------------
if [[ -d "$INSTALL_DIR" ]]; then
    rm -rf "$INSTALL_DIR"
    echo "[ OK ]  Removed ${INSTALL_DIR}."
fi

echo
echo "CloudGuard has been uninstalled."
echo "NOTE: Security hardening already applied to this system (firewall rules,"
echo "SSH configuration, fail2ban, etc.) has NOT been reverted. Restore from"
echo "your preserved backups manually if you need the previous configuration."
