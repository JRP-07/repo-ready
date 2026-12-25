# Templates

Adapt every template to the project and its target (open source, portfolio, private): its name, its install command, its stack. Delete sections that do not apply rather than leaving them empty.

## Contents

- README.md (open source)
- README.md (portfolio)
- README.md (private)
- LICENSE (portfolio, all rights reserved)
- CONTRIBUTING.md
- SECURITY.md
- Bug report issue template
- Feature request issue template
- Pull request template
- Good first issue
- .gitignore starters
- Announcement post

## README.md (open source)

~~~markdown
# <name>

<One sentence: what it does and for whom.>

![demo](docs/demo.gif)

## Features

- <feature>
- <feature>

## Requirements

- <runtime and version>
- <system tools>

## Install

```bash
<one copy-paste command>
```

## Usage

```bash
<the most common command>
```

## Configuration

| Variable | Default | What it does |
|---|---|---|
| `<VAR>` | `<default>` | <effect> |

## Privacy

<Only if the tool sends data anywhere: what is sent, to whom, and how to avoid it.>

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
~~~

## README.md (portfolio)

Written for someone deciding in 10 seconds whether to look closer.

~~~markdown
# <name>

<One sentence: what it is and the problem it solves.>

**[Live demo](<url>)** · **[Video](<url>)**

![screenshot](docs/screenshot.png)

## Features

- <feature>
- <feature>

## Built with

<Language>, <framework>, <database>, <hosting>

## My role

<What the user built. For team projects: the team members and who did what.>

## How it works

<Two or three sentences or a small diagram: the architecture, an interesting problem solved, what was learned.>

## Run it locally

```bash
<clone, install, run>
```

## License

© <year> <name>. All rights reserved.
~~~

## README.md (private)

Written for a teammate, or the user a year from now.

~~~markdown
# <name>

<What it is, in one sentence.>

## Setup

1. <requirements and versions>
2. Copy `.env.example` to `.env` and fill in the values (ask <who> for them).
3. `<install command>`

## Run

```bash
<run command>
```

## Deploy

<Where it runs and how to release, or "not deployed".>

## Notes

<Anything non-obvious: accounts, cron jobs, data locations.>
~~~

## LICENSE (portfolio, all rights reserved)

Only if the user wants it explicit; no file has the same legal effect.

```text
Copyright (c) <year> <name>. All rights reserved.

This repository is published for viewing as a portfolio. No permission is granted to copy, modify or distribute the code without written permission from the author.
```

## CONTRIBUTING.md

```markdown
# Contributing

Thanks for wanting to help.

## Reporting bugs

Open an issue with the steps to reproduce, what you expected and what happened. Include your OS and the version.

## Proposing changes

1. Open an issue first for anything bigger than a small fix, so we can agree on the approach.
2. Fork the repository and create a branch: `git checkout -b fix/short-description`.
3. Keep the change focused. Add or update tests when there are any.
4. Run `<test or lint command>` before opening the pull request.
5. Describe what changed and why in the pull request.

## First contribution?

Look for issues labelled [`good first issue`](../../labels/good%20first%20issue).
```

## SECURITY.md

```markdown
# Security policy

Please do not report security problems in public issues.

Report them privately through [GitHub security advisories](../../security/advisories/new) <or by email to ADDRESS>. You will get an answer within <N days, agreed with the user>.
```

The advisories link works only after *Private vulnerability reporting* is enabled in the repository's Settings → Security. If the user will not enable it, give an email instead.

## Bug report issue template

Path: `.github/ISSUE_TEMPLATE/bug_report.md`

```markdown
---
name: Bug report
about: Something does not work as expected
labels: bug
---

**What happened**

**Steps to reproduce**
1.
2.

**What you expected**

**Environment**
- OS:
- Version:
```

## Feature request issue template

Path: `.github/ISSUE_TEMPLATE/feature_request.md`

```markdown
---
name: Feature request
about: Suggest an idea
labels: enhancement
---

**What problem would this solve?**

**What would you like to happen?**

**Alternatives you considered**
```

## Pull request template

Path: `.github/pull_request_template.md`

```markdown
**What does this change?**

**Why?**

Closes #
```

## Good first issue

A newcomer should be able to finish it in about an hour without asking anything.

```markdown
**Title:** <verb> <specific thing>, e.g. "Add a --version flag"

<Two sentences of context: what exists today and what is missing.>

**Where to look:** `<file>` around `<function or line>`.

**Done when:**
- [ ] <observable result>
- [ ] README mentions it

Label: `good first issue`
```

## .gitignore starters

Start from what applies to the project:

```gitignore
.env
.env.*
!.env.example
*.pem
*.key
*_key
*.log
*.bak
.DS_Store
Thumbs.db
```

Add per stack: Node `node_modules/ dist/ build/ .next/`; Python `__pycache__/ .venv/ venv/ *.pyc .pytest_cache/`; Java `out/ target/ *.class .idea/ *.iml`; Flutter/Android `build/ .gradle/ local.properties`.

## Announcement post

```markdown
**<name>: <one-line benefit>**

I built <what> because <the problem you had>. It <what it does in one sentence>.

- <key feature>
- <key feature>

Open source (<license>): <repo URL>

Feedback and PRs welcome.
```
