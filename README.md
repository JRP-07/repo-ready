# repo-ready

An [Agent Skill](https://agentskills.io) for **Claude Code, Cursor, GitHub Copilot, OpenAI Codex and Gemini CLI** that gets a project ready for GitHub, safely and properly, whether it will be **open source**, a **public portfolio piece** or a **private repo**.

[Leer en español](README.es.md)

## What it does

Ask your AI assistant something like *"I want to upload this project to GitHub"*, *"open source this"* or *"is this safe to make public?"* and the skill walks through seven phases:

1. **What kind of repo?** Open source, portfolio or private, and whether the project can go there: authorship, employer or client code, class assignments, co-authors, third-party assets, personal data, misuse risks.
2. **Scan.** Runs `scan.sh` over the files and the whole git history: API keys and tokens, private keys, `.env` files, databases, personal emails in commits, personal paths, large files and leftovers.
3. **Clean.** Revoke-first guidance for leaked secrets, `.gitignore`, untracking, and history rewrites (fresh start or keep the commits) with backups and verification.
4. **Commit identity.** Switches commits to your GitHub `noreply` email and explains how to work with more than one GitHub account.
5. **The right files for the target.**

   | Open source | Portfolio | Private |
   |---|---|---|
   | LICENSE, README for users, CONTRIBUTING, SECURITY, issue and PR templates | README with screenshots, live demo, stack and your role; no license or "all rights reserved" | README with setup steps for teammates |

6. **Publish.** Creates the repo or changes its visibility with `gh`, only after you say yes.
7. **What next.** Good first issues and releases for open source; pinning, a live demo and a LinkedIn post for a portfolio; CI and shared secrets for a private team repo.

The assistant never pushes, rewrites history, creates a repository or changes visibility without asking first.

## Install

**Claude Code**, as a plugin:

```
/plugin marketplace add JRP-07/repo-ready
/plugin install repo-ready@repo-ready
```

**Any supported tool**, with the installer:

```bash
git clone https://github.com/JRP-07/repo-ready.git
cd repo-ready
./install.sh cursor copilot
```

| Tool | `./install.sh` name | Installed for your user in | With `--project DIR` |
|---|---|---|---|
| Claude Code | `claude` | `~/.claude/skills/` | `.claude/skills/` |
| Cursor | `cursor` | `~/.cursor/skills/` | `.cursor/skills/` |
| GitHub Copilot (VS Code, CLI) | `copilot` | `~/.copilot/skills/` | `.github/skills/` |
| OpenAI Codex | `codex` | `~/.agents/skills/` | `.agents/skills/` |
| Gemini CLI | `gemini` | `~/.gemini/skills/` | `.gemini/skills/` |

Use `./install.sh all` for every tool, and `--project path/to/project` to install it in one project only (commit that folder to share it with your team). Run the installer again after `git pull` to update.

The skill is a plain `SKILL.md` folder following the [Agent Skills](https://agentskills.io) format, so any other tool that reads that format can use `skills/repo-ready/` as is.

## Usage

**Requirements:** `git` and `bash` (Linux, macOS, or Git Bash/WSL on Windows). The [GitHub CLI](https://cli.github.com) (`gh`) is optional: without it the assistant tells you the steps to do on github.com.

1. Open your AI tool in the project folder you want to publish.
2. Ask in your own words, in English or Spanish. For example:
   - *"I want to upload this project to GitHub as open source"*
   - *"Is this repo safe to make public?"*
   - *"Prepare this for my portfolio"*
   - *"Back this up to a private repo"*
3. The skill starts on its own when the request matches. To call it explicitly: `/repo-ready` in Claude Code (`/repo-ready:repo-ready` if you installed the plugin), or mention "repo-ready" in Cursor, Copilot, Codex or Gemini CLI.
4. Answer its questions (what kind of repo, who wrote the code) and approve or reject each step. It reports what it found and what it changed at the end.

**Uninstall:** `/plugin uninstall repo-ready@repo-ready` in Claude Code, or delete the `repo-ready` folder from the tool's skills folder in the table above.

## The scanner on its own

`scan.sh` also works on its own, without any AI tool. It needs `bash` and `git`, and uses [gitleaks](https://github.com/gitleaks/gitleaks) as well if it is installed.

```bash
bash skills/repo-ready/scripts/scan.sh path/to/project
```

It prints findings with secrets masked and exits with code `1` when something must be fixed before pushing, so it can run in CI or a pre-push hook.

```
== Secrets in current files
config.py:4  hardcoded-credential  password = "supe…"

== Secrets in git history (all commits)
config.py (history, 1 commits, e.g. 2fa693a)  google-api-key  AIza…

== Commit emails
personal emails exposed in history: 1

== Summary
high: 4   warnings: 3
Do not publish until every high finding is fixed.
```

## Limits

The scanner uses patterns, so it can miss secrets in unusual formats and flag harmless strings. Treat it as a first pass, not a guarantee. A secret that was ever pushed must be revoked, even after it is removed from history.

## Contributing

New detection patterns, templates and translations are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
