# CLAUDE.md

Project instructions for Claude Code in this repository. Keep it short: what a new session
cannot learn from the code. README.md says what the repository is; CONTRIBUTING.md how to work
on it.

## Commands

- `npm ci`, then `npm test`, `npm run lint`, `npm run format:check`: the `ci` leg of CI.
- `nix develop` (or direnv): Node from `.nvmrc`, plus git.
- `nix flake check`: treefmt, the drift checks on the files repo-kit generates, and the
  `repo-shape` check.
- `nix run .#write-files`: regenerate LICENSE, .envrc, .editorconfig, .gitignore,
  .devcontainer/devcontainer.json, .github/dependabot.yml and .claude/settings.json from the
  `repoKit` options in flake.nix. Edit the options, never those files.

## Releases and deploys: a push is not harmless

- **Commit type decides a release.** `release-please.yml` runs on every push to main; a
  `feat:` or `fix:` commit opens a release PR. Merging that PR tags a release and runs
  `deploy.yml` (clasp push + deployment) to production. Use `ci:`, `chore:`, `docs:`, `build:`
  or `test:` for changes that must not release.
- **`clasp push` alone changes live sign-in.** The OAuth callback (`jsonResumeAuthCallback`)
  runs the project's Head code for every user, not the versioned deployment (the script's
  Executions log labels callback rows "Head"). Run `npm test` before every push.
- Release PRs are merged by hand, never armed (`auto-merge.yml` skips `release-please--`).

## Conventions

- Conventional Commits with `Signed-off-by` (`git commit -s`); CI's `dco` job checks PRs.
- Commits and PRs carry no AI attribution (.claude/settings.json sets it; CI's no-ai-trailer
  step enforces it).
