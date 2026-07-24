# Changelog

All notable changes to this project are documented in this file.
This project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-07-16

### Added
- Initial public release of CloudGuard.
- Core orchestrator `cloudguard.sh` with `--all`, per-module flags,
  `--dry-run`, `--silent`, `--interactive`, `--version`, and `--help`.
- Modules: `system_update`, `firewall`, `ssh_hardening`, `user_security`,
  `fail2ban`, `permissions`, `audit`, `logging`, `cleanup`, `report`.
- Shared library (`modules/common.sh`) with logging, dry-run aware command
  execution, backup helpers, dependency checking, and OS detection.
- `install.sh` / `uninstall.sh` with optional weekly systemd audit timer.
- Test suite covering firewall, SSH, and permissions verification.
- Full documentation set: installation, usage, architecture, troubleshooting.
- MIT License.

### Security
- SSH hardening validates configuration with `sshd -t` before restarting the
  service and automatically reverts on validation failure.
- Firewall module always allows the configured SSH port before enabling UFW
  to prevent remote lockout.
- All configuration files are backed up before modification.

## Planned for future releases

See the "Future Improvements" section of `README.md` for the current
roadmap (SELinux/AppArmor profiles, container hardening, CIS benchmark
scoring, multi-distro support, Slack/webhook alerting).
