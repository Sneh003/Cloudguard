# CloudGuard

**Automated Linux Cloud Hardening Framework for Ubuntu Server**

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Platform](https://img.shields.io/badge/platform-Ubuntu%2022.04%20%7C%2024.04-orange.svg)
![Shell](https://img.shields.io/badge/shell-Bash-green.svg)
![Cloud](https://img.shields.io/badge/cloud-GCP%20%7C%20Azure%20%7C%20AWS-lightgrey.svg)
![Version](https://img.shields.io/badge/version-1.0.0-brightgreen.svg)
![Status](https://img.shields.io/badge/status-active-success.svg)

CloudGuard is a modular Bash security automation framework that hardens
Ubuntu 22.04/24.04 cloud servers running on **GCP**, **Azure**, or **AWS**.
It configures the firewall, hardens SSH, protects against brute-force
login attempts, audits users and file permissions, sets up logging, and
generates a security report — all from a single command.

```
sudo cloudguard --all
```

---

## Table of Contents

- [Features](#features)
- [Quick Start](#quick-start)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Architecture](#architecture)
- [Security Controls Implemented](#security-controls-implemented)
- [Project Structure](#project-structure)
- [Screenshots](#screenshots)
- [Testing](#testing)
- [Future Improvements](#future-improvements)
- [Contributing](#contributing)
- [License](#license)

---

## Features

- **System hardening** — patch management, unattended security upgrades, unused package removal, running-service audit
- **Firewall automation (UFW)** — default-deny incoming, safe SSH allowlisting before enable, legacy port blocking, logging
- **SSH hardening** — disables root login & password auth, connection limits, idle timeout, `sshd -t` validation with automatic rollback on error
- **User & account security** — UID 0 audit, NOPASSWD sudoers scan, empty-password detection, optional secure admin user provisioning
- **Brute-force protection** — Fail2Ban install & jail configuration tuned via `config.conf`
- **File permission hardening** — `/etc/shadow`, `/etc/passwd`, SSH keys, sudoers, SUID/SGID and world-writable file scans
- **Logging & monitoring** — rsyslog, auditd, persistent journald, CloudGuard's own log rotation
- **Cleanup** — disables risky legacy services (telnet, rsh, NFS, etc.), clears stale `/tmp` files, trims old backups
- **Security reporting** — pass/fail/skip summary with recommendations, saved to `logs/reports/`
- **CLI-first design** — run everything or just one module, `--dry-run` preview mode, `--silent` mode for cron/systemd
- **Safety by default** — automatic backups before every file modification, lockout-prevention ordering, no destructive action without confirmation or explicit config

## Quick Start

```bash
git clone https://github.com/yourusername/cloudguard.git
cd cloudguard
sudo ./install.sh
sudo cloudguard --all --dry-run   # preview
sudo cloudguard --all             # apply
```

## Installation

See [`docs/installation.md`](docs/installation.md) for full prerequisites
and step-by-step instructions, including the optional weekly audit timer.

## Usage Examples

```bash
./cloudguard.sh --all               # run every hardening module
./cloudguard.sh --firewall          # configure UFW only
./cloudguard.sh --ssh               # harden SSH only
./cloudguard.sh --audit             # read-only security audit
./cloudguard.sh --report            # generate a report from the last run
./cloudguard.sh --all --dry-run     # preview every change, apply nothing
./cloudguard.sh --all --silent      # unattended run for cron/systemd
./cloudguard.sh --help              # full option list
```

Full walkthrough with recommended first-run order: [`docs/usage.md`](docs/usage.md).

## Architecture

```
cloudguard.sh  →  config/config.conf  →  modules/common.sh  →  modules/*.sh  →  report.sh
```

`cloudguard.sh` is a thin orchestrator that sources a shared helper library
and a set of independent modules, each responsible for one area of
hardening. Modules run in a safe, fixed order (firewall opens the SSH port
*before* enabling itself; SSH changes are validated with `sshd -t` and
auto-reverted on failure) and every check/change is logged to a results
file that `report.sh` turns into a human-readable summary.

Full diagram and design rationale: [`docs/architecture.md`](docs/architecture.md).

## Security Controls Implemented

| Category            | Control                                                        |
|----------------------|-----------------------------------------------------------------|
| Patch management     | `apt-get update/upgrade`, unattended security upgrades           |
| Network              | UFW default-deny incoming, explicit allowlist, legacy port denies |
| Remote access         | SSH root login disabled, password auth disabled, key-only login  |
| Brute-force defense    | Fail2Ban jail for sshd, configurable ban/find time and retries    |
| Account hygiene        | UID 0 audit, NOPASSWD scan, empty password scan, optional admin user |
| File integrity          | Sensitive file permission/ownership enforcement, SUID/SGID audit  |
| Logging                | rsyslog, auditd, persistent journald, log rotation                |
| Attack surface          | Disables telnet/rsh/rlogin/vsftpd/NFS/avahi/cups if present        |
| Reporting               | Pass/fail/skip summary with actionable recommendations             |

## Project Structure

```
CloudGuard/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── CONTRIBUTING.md
├── .gitignore
├── install.sh
├── uninstall.sh
├── cloudguard.sh
├── config/
│   └── config.conf
├── modules/
│   ├── common.sh
│   ├── system_update.sh
│   ├── firewall.sh
│   ├── ssh_hardening.sh
│   ├── user_security.sh
│   ├── fail2ban.sh
│   ├── permissions.sh
│   ├── audit.sh
│   ├── logging.sh
│   ├── cleanup.sh
│   └── report.sh
├── logs/
├── backups/
├── tests/
│   ├── test_firewall.sh
│   ├── test_ssh.sh
│   └── test_permissions.sh
└── docs/
    ├── installation.md
    ├── usage.md
    ├── architecture.md
    └── troubleshooting.md
```

## Screenshots

> _Add terminal screenshots or asciinema recordings here, for example:_
> - `docs/images/cloudguard-run-all.png` — a full `--all` run
> - `docs/images/cloudguard-report.png` — a generated security report
> - `docs/images/cloudguard-dry-run.png` — `--dry-run` preview output

## Testing

```bash
sudo tests/test_firewall.sh
sudo tests/test_ssh.sh
sudo tests/test_permissions.sh
```

Each test script is read-only and safe to run at any time; it verifies the
current system state against the expected hardened configuration and exits
non-zero if any check fails.

## Future Improvements

- AppArmor/SELinux profile automation
- CIS Benchmark scoring and gap analysis
- Container/Docker host hardening module
- Multi-distro support (Debian, RHEL/Rocky)
- Webhook/Slack/email alerting on audit failures
- Terraform/Ansible wrapper for fleet-wide deployment

## Contributing

Contributions are welcome — see [`CONTRIBUTING.md`](CONTRIBUTING.md) for
style guidelines, the module contract, and the PR process.

## License

Released under the [MIT License](LICENSE).
