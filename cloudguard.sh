#!/usr/bin/env bash
###############################################################################
# CloudGuard - Automated Linux Cloud Hardening Framework
# Main entry point / orchestrator
#
# Usage: ./cloudguard.sh [OPTIONS]
# Run './cloudguard.sh --help' for full usage information.
###############################################################################

set -uo pipefail

# ---------------------------------------------------------------------------
# Resolve paths (works whether run from /opt/cloudguard or a checked-out repo)
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
MODULES_DIR="${SCRIPT_DIR}/modules"
CONFIG_FILE="${SCRIPT_DIR}/config/config.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "[FAIL] Configuration file not found at ${CONFIG_FILE}" >&2
    exit 1
fi

# shellcheck disable=SC1090
source "$CONFIG_FILE"

# Allow running from a repo checkout: default log/backup dirs to local folders
# if /opt/cloudguard doesn't exist (e.g. running tests without installing).
if [[ ! -d "$CLOUDGUARD_HOME" ]]; then
    LOG_DIR="${SCRIPT_DIR}/logs"
    BACKUP_DIR="${SCRIPT_DIR}/backups"
    LOG_FILE="${LOG_DIR}/cloudguard.log"
fi

mkdir -p "$LOG_DIR" "$BACKUP_DIR" 2>/dev/null

export RESULTS_FILE="${LOG_DIR}/results_$(date '+%Y%m%d_%H%M%S')_$$.tsv"
: > "$RESULTS_FILE" 2>/dev/null || RESULTS_FILE="/tmp/$(basename "$RESULTS_FILE")"

# shellcheck disable=SC1090
source "${MODULES_DIR}/common.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/system_update.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/firewall.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/ssh_hardening.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/user_security.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/fail2ban.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/permissions.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/audit.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/logging.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/cleanup.sh"
# shellcheck disable=SC1090
source "${MODULES_DIR}/report.sh"

# ---------------------------------------------------------------------------
# Usage / help text
# ---------------------------------------------------------------------------
print_version() {
    echo "CloudGuard v${CLOUDGUARD_VERSION:-unknown}"
}

print_help() {
    cat <<EOF
$(print_version)
Automated Linux Cloud Hardening Framework for Ubuntu 22.04 / 24.04

USAGE:
    ./cloudguard.sh [OPTIONS]

MODULE OPTIONS:
    --all               Run all hardening modules in the recommended order
    --update            Run system update & patch management only
    --firewall          Configure and enable UFW only
    --ssh               Run SSH hardening only
    --users             Run user/account security audit only
    --fail2ban          Install/configure Fail2Ban only
    --permissions       Audit and fix file permissions only
    --audit             Run read-only security audit only
    --logging           Configure logging & monitoring only
    --cleanup           Disable unused services & clean temp files only
    --report            Generate a report from the most recent run's results

BEHAVIOR OPTIONS:
    --interactive       Prompt for confirmation before risky changes (default)
    --silent            Suppress non-error console output (still logs to file)
    --dry-run           Show what would be done without changing anything
    -v, --version       Print version information
    -h, --help          Show this help message

EXAMPLES:
    sudo ./cloudguard.sh --all
    sudo ./cloudguard.sh --firewall --ssh
    sudo ./cloudguard.sh --all --dry-run
    sudo ./cloudguard.sh --audit --report
    sudo ./cloudguard.sh --all --silent

NOTES:
    - Most modules require root privileges (run with sudo).
    - Configuration lives in config/config.conf.
    - All modified system files are backed up to backups/ before changes.
    - Logs are written to logs/cloudguard.log.

Project: CloudGuard - https://github.com/yourusername/cloudguard
License: MIT
EOF
}

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
RUN_UPDATE="no"
RUN_FIREWALL="no"
RUN_SSH="no"
RUN_USERS="no"
RUN_FAIL2BAN="no"
RUN_PERMISSIONS="no"
RUN_AUDIT="no"
RUN_LOGGING="no"
RUN_CLEANUP="no"
RUN_REPORT="no"
ANY_MODULE_SELECTED="no"

if [[ $# -eq 0 ]]; then
    print_help
    exit 0
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --all)
            RUN_UPDATE="yes"; RUN_FIREWALL="yes"; RUN_SSH="yes"; RUN_USERS="yes"
            RUN_FAIL2BAN="yes"; RUN_PERMISSIONS="yes"; RUN_AUDIT="yes"
            RUN_LOGGING="yes"; RUN_CLEANUP="yes"; RUN_REPORT="yes"
            ANY_MODULE_SELECTED="yes"
            ;;
        --update)      RUN_UPDATE="yes";      ANY_MODULE_SELECTED="yes" ;;
        --firewall)    RUN_FIREWALL="yes";    ANY_MODULE_SELECTED="yes" ;;
        --ssh)         RUN_SSH="yes";         ANY_MODULE_SELECTED="yes" ;;
        --users)       RUN_USERS="yes";       ANY_MODULE_SELECTED="yes" ;;
        --fail2ban)    RUN_FAIL2BAN="yes";    ANY_MODULE_SELECTED="yes" ;;
        --permissions) RUN_PERMISSIONS="yes"; ANY_MODULE_SELECTED="yes" ;;
        --audit)       RUN_AUDIT="yes";       ANY_MODULE_SELECTED="yes" ;;
        --logging)     RUN_LOGGING="yes";     ANY_MODULE_SELECTED="yes" ;;
        --cleanup)     RUN_CLEANUP="yes";     ANY_MODULE_SELECTED="yes" ;;
        --report)      RUN_REPORT="yes";      ANY_MODULE_SELECTED="yes" ;;
        --interactive) SILENT_MODE="no" ;;
        --silent)      SILENT_MODE="yes" ;;
        --dry-run)     DRY_RUN="yes" ;;
        -v|--version)  print_version; exit 0 ;;
        -h|--help)     print_help; exit 0 ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Run './cloudguard.sh --help' for usage." >&2
            exit 1
            ;;
    esac
    shift
done

if [[ "$ANY_MODULE_SELECTED" == "no" ]]; then
    print_help
    exit 0
fi

# ---------------------------------------------------------------------------
# Pre-flight checks
# ---------------------------------------------------------------------------
log_step "CloudGuard v${CLOUDGUARD_VERSION:-unknown} starting"
log_info "Dry-run: ${DRY_RUN} | Silent: ${SILENT_MODE}"
check_os_supported

EXIT_STATUS=0

# ---------------------------------------------------------------------------
# Module execution (recommended order)
# ---------------------------------------------------------------------------
[[ "$RUN_UPDATE" == "yes" ]]      && { module_system_update  || EXIT_STATUS=1; }
[[ "$RUN_FIREWALL" == "yes" ]]    && { module_firewall       || EXIT_STATUS=1; }
[[ "$RUN_SSH" == "yes" ]]        && { module_ssh_hardening   || EXIT_STATUS=1; }
[[ "$RUN_USERS" == "yes" ]]      && { module_user_security   || EXIT_STATUS=1; }
[[ "$RUN_FAIL2BAN" == "yes" ]]   && { module_fail2ban        || EXIT_STATUS=1; }
[[ "$RUN_PERMISSIONS" == "yes" ]] && { module_permissions    || EXIT_STATUS=1; }
[[ "$RUN_LOGGING" == "yes" ]]    && { module_logging         || EXIT_STATUS=1; }
[[ "$RUN_CLEANUP" == "yes" ]]    && { module_cleanup         || EXIT_STATUS=1; }
[[ "$RUN_AUDIT" == "yes" ]]      && { module_audit           || EXIT_STATUS=1; }
[[ "$RUN_REPORT" == "yes" ]]     && { module_report          || EXIT_STATUS=1; }

log_step "CloudGuard run complete. Exit status: ${EXIT_STATUS}"
exit "$EXIT_STATUS"
