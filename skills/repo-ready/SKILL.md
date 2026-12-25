---
name: repo-ready
description: Get a project ready to go up to GitHub safely and properly, whether it will be open source, a public portfolio piece or a private repository. Decides what kind of repo it should be and whether it can be published, scans files and git history for leaked keys, personal data and private emails, cleans them up, fixes the commit identity, adds the right files for that kind of repo (LICENSE, README, CONTRIBUTING, SECURITY, templates), publishes or changes visibility with gh only when asked, and leaves a plan to grow it or show it off. Use this skill whenever the user wants to upload, push, publish, open source, make public, back up to GitHub or share a project, script or class assignment, asks whether a repo is safe to publish or to make public, wants to clean secrets or emails out of a repo, or wants a repo to look professional for a portfolio or for contributors, even if they never say "GitHub".
---

# repo-ready

Take a project from "works on my machine" to a GitHub repository that is safe, looks right for its purpose and is easy for its readers to use: contributors for open source, recruiters and visitors for a portfolio, teammates or a future self for a private repo.

Answer in the user's language. Work through the phases in order with a one- or two-line status after each, and save the full write-up for the final report. Most of the value is in what you catch before anything is pushed: a key in a public repo has to be treated as leaked even if it is deleted a minute later, and a private repo stops being private the day someone is added to it, forks it or flips it public.

## Ground rules

- **Nothing outward-facing without a clear yes.** Creating a repository, pushing, force-pushing, changing visibility and rewriting history each need the user's explicit go-ahead in this conversation. Preparing files locally does not.
- **Read before you publish.** Every file that will be pushed gets looked at, at least by the scan. If something cannot be read, it does not get pushed.
- **Never print a full secret.** When reporting a finding, show the file, line or commit and the first 4 characters followed by `…`.
- **Local edits are fine, history is not.** Inside the project you may add files, move secrets to environment variables and untrack files without asking; say what you changed. If the project is not a git repo or mixes personal files with the code, prepare the repo in a new folder and copy only what belongs there.
- **Keep going while you wait.** When you need an answer (kind of repo, authorship, license, account), ask it and continue with the steps that do not depend on it.

## Phase 1 — What kind of repo, and can it go there?

Pick the target with the user. If they already said it ("open source it", "for my portfolio", "just a private backup"), do not ask again.

| Target | Visibility | Who reads it | License | Extra files |
|---|---|---|---|---|
| **Open source** | Public | Users and contributors | Open source license (MIT, Apache-2.0, GPL-3.0) | CONTRIBUTING, SECURITY, issue and PR templates |
| **Portfolio / showcase** | Public | Recruiters, clients, classmates, visitors | None, or "All rights reserved" | Screenshots, live demo link, tech stack |
| **Private** | Private | The user, teammates, a client | None (a client's own terms if it is client work) | Setup steps for teammates |

Explain the difference that matters when the user hesitates between the first two: with an open source license anyone may reuse the code; with no license the code can be viewed (and forked on GitHub, per GitHub's terms) but not legally reused. Portfolio is a fine choice for class projects, hackathon entries and apps they may sell later.

Then check that the project can go to that target. Look at the code, the README and the git log (`git log --format='%an <%ae>' | sort | uniq -c`), and ask only what you cannot find out.

| Question | Matters for | If the answer is bad |
|---|---|---|
| Was it written for an employer or a client? | All | It belongs to them: only their organization's repos, or nowhere, unless they agree in writing |
| Is it a class assignment? | Public | Some universities forbid publishing solutions; suggest private, or public after the course ends |
| Did other people write part of it (several git authors, a team project)? | Public | Needs the co-authors' agreement; in a portfolio, credit them in the README |
| Third-party code, assets, music, fonts or images? | Public | Check each license; remove or credit what cannot be redistributed |
| Personal data (databases, user exports, screenshots, contacts, finances)? | All | Remove it from files and history; private does not mean safe |
| Could it be misused once public (live trading strategies, scrapers that break a site's terms, exam-cheating helpers)? | Public | Suggest neutral defaults, or private |
| Does it show something worth showing (more than a stub or a hello world)? | Portfolio | Say so honestly: suggest finishing it first, or keeping it private |

Give a short verdict: **ready for <target>**, **ready after fixes** (list them) or **not for <target>** (say why and suggest the target that works). For several projects at once, one row per project in a table.

## Phase 2 — Scan

Run the bundled scanner, whatever the target:

```bash
bash <skill-dir>/scripts/scan.sh <project-path>
```

It checks the working tree and the whole git history (naming a commit for each finding) for API keys and tokens, private key files, `.env` files, databases, personal emails in commit metadata, personal paths, large files and leftover backups, and lists which project files exist. If `gitleaks` is installed it runs that too. Read its whole report. Never run `git log -p` or `cat` on files with findings unfiltered: that prints the full secrets into the conversation. If you need context, show only the line number or mask the value.

Then look yourself at what a regex cannot judge: real names, phone numbers or addresses in sample data, internal URLs, and prompts or defaults that would look bad in public.

The "Project files" part of the report lists everything an open source repo might have; for a portfolio or private repo, missing CONTRIBUTING, SECURITY or templates is expected, not a problem.

## Phase 3 — Clean

Fix in this order, and tell the user what you changed. This applies to private repos too.

1. **Leaked secrets.** A secret that was ever committed must be **revoked and replaced at the provider first**: removing it from git does not un-leak it if anyone already cloned, if CI logs printed it or if the repo was ever public. Then move it out of the code: environment variables, a config file outside the repo, or a git-ignored `.env` with a committed `.env.example` that has placeholder values.
2. **Files that should not be tracked.** Add them to `.gitignore` and untrack them with `git rm --cached <file>`.
3. **History.** If secrets, personal data or a private email are in past commits, history has to be rewritten. Settle the commit identity (Phase 4) before rewriting, so the new commits carry the right email. Explain that commit hashes change and that a force push is needed if it was already pushed, then ask before doing it. Offer the two options:
   - **Fresh start** (best for small or never-pushed repos): one new commit with the cleaned files on an orphan branch (`git checkout --orphan clean && git add -A && git commit -m "Initial commit" && git branch -M clean main`), then `git reflog expire --expire=now --all && git gc --prune=now`.
   - **Keep the commits**: prefer `git filter-repo` if installed (`--replace-text`, `--path … --invert-paths`, `--mailmap`). Without it, `git filter-branch` with `--index-filter 'git rm --cached --ignore-unmatch <file>'` to drop files, `--tree-filter "sed -i …"` to replace text inside files, `--env-filter` for emails and `--msg-filter` for messages.

   Either way: a fresh start commits the cleaned files itself; keeping the commits needs pending changes committed or stashed first (a rewrite needs a clean tree); back up with `git clone --mirror` to a folder outside the project, and warn that the backup still holds the secrets and must be deleted once the result is verified; verify afterwards (scan again, and `git rev-parse HEAD^{tree}` before and after when only metadata changed); delete `refs/original/` with `git update-ref -d`.
4. **Leftovers.** `.bak`, old versions, build output, `node_modules`, logs, OS files.

## Phase 4 — Commit identity

Commits pushed to a public repo expose the author's email to anyone, and a private repo can become public later. Check `git config user.email` and the emails in history.

- Recommend the GitHub private address `<id>+<login>@users.noreply.github.com`. Get it with `gh api user -q '"\(.id)+\(.login)@users.noreply.github.com"'` for the logged-in account, or `gh api users/<login> -q .id` for another one. Without `gh` or network, the user finds it in GitHub → Settings → Emails.
- Set it for this repo (`git config user.email …`), and offer to set it globally.
- If history already has a personal email, offer to rewrite it to the noreply address of the same account (Phase 3 rules apply). For a private repo that will stay private this is optional; say so.
- If the user has several GitHub accounts, ask which one should own the repo and which should author the commits. Explain `gh auth switch` (which account pushes) versus `git config user.email` (who the commits are attributed to), and `includeIf "gitdir:…"` in `~/.gitconfig` for automatic switching by folder.
- Suggest enabling *Keep my email addresses private* and *Block command line pushes that expose my email* in GitHub Settings → Emails.

## Phase 5 — The right files for the target

Add what the target needs and nothing more. Templates are in `references/templates.md`; adapt them, do not paste them blindly.

**Every target**

- **.gitignore** suited to the stack.
- **README.md** written for that target's reader (templates per target).
- Defaults that work on someone else's machine: no personal paths, no hard-coded usernames, setup steps that actually run.

**Open source**

- **LICENSE.** Ask if they have a preference. Default to MIT for small tools and apps; Apache-2.0 when patents matter; GPL-3.0 if they want derivatives to stay open. The copyright line uses the name the user wants public, which may be a handle rather than their legal name.
- README in English for reach, with a translated `README.<lang>.md` when the user or the audience speaks another language.
- **CONTRIBUTING.md**, **SECURITY.md**, `.github/ISSUE_TEMPLATE/` and `.github/pull_request_template.md`. For a tiny script, CONTRIBUTING and SECURITY are enough; do not bury a 100-line tool in boilerplate.

**Portfolio / showcase**

- README that sells it in 10 seconds: what it is, screenshots or a GIF, live demo link if there is one, tech stack, what the user built (and who else did, for team projects), what they learned or how it was made. Ask for what you cannot see in the code (the course, the team, what they learned); leave out a section rather than invent it.
- The "All rights reserved" line at the end of the README is enough; add a `LICENSE` file only if they want it explicit. No CONTRIBUTING or issue templates.
- Write the README in the language of the audience they want to reach; offer a second language if they apply to jobs abroad.

**Private**

- README with what it is and how to set it up and run it (a teammate, or the user in a year, should manage without asking).
- No license file unless it is client work and the client has terms.
- For a team: suggest branch protection on `main` and adding collaborators with the least role they need.

**Before publishing**

- Leave no broken promises from templates: drop the demo image line until an image exists, drop the test command when there are no tests, and ask before SECURITY.md commits the user to a response time. Private reporting through advisories needs *Private vulnerability reporting* enabled in the repo's Settings → Security; otherwise give an email.
- **Commit the result** (`git add -A && git commit -m "Prepare repository"`) once the user has seen the changes and the identity is set; while questions are still open, leave the changes uncommitted. Pushing sends only what is committed.

## Phase 6 — Publish (only when asked)

Show the final file list and the scan result, then ask: which account, which name, public or private. With a yes:

```bash
gh repo create <owner>/<name> --public --source=. --push --description "<one line>"
gh repo edit <owner>/<name> --add-topic <t1>,<t2>,<t3>
```

Use `--private` for a private target. For a repo that already exists on GitHub, push to its remote; to change its visibility, first scan its whole history as above, then `gh repo edit <owner>/<name> --visibility public --accept-visibility-change-consequences` with the user's yes (stars and watchers can be lost when going private).

Run the scan once more right before pushing. After pushing, confirm with `gh repo view` and by fetching one file through the API, and give the user the URL.

## Phase 7 — What next

Finish with a short, concrete list for that target.

**Open source**

- A demo GIF at the top of the README (the single biggest improvement for most tools).
- 3–5 issues labelled `good first issue`, written so a newcomer can start in an hour.
- A first tagged release (`v0.1.0` or `v1.0.0`) and a `CHANGELOG.md`.
- Publishing as a package (npm, PyPI, a Homebrew tap, an AUR package) when it fits: dependents and downloads are what most open source programs and sponsors measure.
- Two or three places where its users actually gather, with a draft announcement post. Never post on the user's behalf.

**Portfolio / showcase**

- Pin it on the GitHub profile and add a profile README if they have none.
- Deploy a live demo where it fits (GitHub Pages, Vercel, Netlify, Render) and link it in the README and the repo's About.
- Topics and a one-line About, so it shows up in searches.
- A short post or entry for LinkedIn, a CV or a personal site, drafted for them.

**Private**

- A simple CI check (lint or tests) if there are teammates.
- Where secrets live for the team (a password manager, GitHub Actions secrets), so nobody commits them again.
- A note on what to run through this skill again before the repo is ever made public.

## Final report

End with: the target and verdict, what was found and fixed (secrets as masked references only), files added, identity settings, the repo URL and visibility if pushed, and the next-steps list. Keep it short and scannable.
