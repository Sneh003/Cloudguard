# Contributing to CloudGuard

Thanks for considering a contribution! CloudGuard aims to stay a
lightweight, dependency-free Bash framework that's easy to read, audit, and
extend — please keep that spirit in mind.

## Getting started

```bash
git clone https://github.com/yourusername/cloudguard.git
cd cloudguard
```

Test changes in a disposable Ubuntu 22.04/24.04 VM or container — never on a
production system. Most modules are destructive by nature (that's the
point), so a snapshot/rollback-capable environment is strongly recommended.

## Code style

- Use `#!/usr/bin/env bash` and `set -uo pipefail` (or `set -euo pipefail`
  for standalone scripts like `install.sh`).
- Source `modules/common.sh` for logging (`log_info`, `log_ok`, `log_warn`,
  `log_error`, `log_step`) rather than raw `echo`.
- Wrap any state-changing command in the `run` helper so it automatically
  supports `--dry-run`.
- Back up any file before modifying it with `backup_file`.
- Record every check/change with `record_result "<module>:<task>" <PASS|FAIL|SKIP> "<details>"`
  so it surfaces correctly in `--report`.
- Comment non-obvious logic, especially anything touching authentication or
  network access.
- Run [ShellCheck](https://www.shellcheck.net/) against any script you touch:
  ```bash
  shellcheck modules/your_module.sh
  ```

## Adding a new module

See `docs/architecture.md` → "Extending CloudGuard" for the exact contract
a new module must follow, including wiring it into `cloudguard.sh` and
adding a corresponding test in `tests/`.

## Submitting changes

1. Fork the repository and create a feature branch:
   `git checkout -b feature/short-description`
2. Make your changes, following the style guide above.
3. Add or update tests in `tests/` covering your change.
4. Update `CHANGELOG.md` under an "Unreleased" heading.
5. Open a pull request describing:
   - What the change does and why
   - How you tested it (OS/version, module(s) run)
   - Any new configuration options added to `config/config.conf`

### Suggested commit message format

```
<type>(<module>): short summary

Longer description if needed.

Types: feat, fix, docs, test, refactor, chore, security
Example: feat(fail2ban): add support for nginx jail
```

## Reporting security issues

If you discover a security vulnerability in CloudGuard itself (as opposed to
a hardening gap it should address), please open a GitHub issue clearly
marked `[SECURITY]` rather than a public pull request with exploit details,
so maintainers can coordinate a fix first.

## Code of conduct

Be respectful, assume good intent, and keep discussion focused on technical
merit. This is a security tool used on real production infrastructure —
review changes carefully and thoughtfully.
