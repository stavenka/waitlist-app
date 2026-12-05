# How we work in this repository

These rules apply to every session (Claude or anyone else) working on the arbitrica.com website.

## Start of every session
- Run `git pull` before changing anything.

## After each change
- Only once Art has checked the change and it works:
  1. Show him `git status`.
  2. Commit with a one-line message that says what changed and why.
  3. `git push`.
- One change per commit. Do not bundle unrelated changes.

## Secrets
- Never commit secrets: passwords, API keys, tokens, `.env` files, `*credentials*.json`, Google service-account keys.
- Secrets live in the local `.env` (ignored by git) and in Render's Environment settings. `.env.example` lists the names with empty values. Code reads them through `process.env`.
- Before every commit, check `git status` for files that look secret.

## Never do without asking Art first
- `git push --force` or any other history rewrite (rebase of pushed commits, amend of pushed commits, filter-repo).
- Deleting the repository, a branch, or files on GitHub.

## When a push is refused
- Someone else changed the repository: run `git pull` first, then push.
- If the pull gives a conflict, explain to Art in plain words what clashes and the options, before resolving it.

## Undoing something
- Every earlier commit can be restored. Before undoing, explain the options to Art (for example `git revert` to add a new commit that cancels one, or restoring a single file from an older commit) and wait for his choice.

## Deploying the live site
- Deploy only with `scripts/deploy.sh` (see README.md). It publishes the current `main` from GitHub to arbitrica.com.
- Files listed in `.deployignore` (test files, docs, scripts) never go to the live site.
