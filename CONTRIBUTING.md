# Contributing

Thanks for wanting to help. Issues and pull requests are welcome in English or Spanish.

## Good places to start

- **Detection patterns.** Add a provider's key format to the `patterns` list in `skills/repo-ready/scripts/scan.sh`. Include a fake example in the pull request description, never a real key.
- **Templates.** Improve or add templates in `skills/repo-ready/references/templates.md`.
- **Translations** of the README.

## Testing a change to the scanner

1. Create a throwaway repository with a fake secret committed and then deleted.
2. Run `bash skills/repo-ready/scripts/scan.sh <that repo>` and check that the finding appears masked and the exit code is `1`.
3. Run it on a clean repository and check the exit code is `0`.
4. Run `bash -n skills/repo-ready/scripts/scan.sh` and, if you have it, `shellcheck`.

## Testing a change to the skill

Run `./install.sh --project <a test project> claude` (or `cursor`, `copilot`…), open that tool in the test project and ask it to prepare the project for GitHub.

## Pull requests

Keep them focused and describe what changed and why.
