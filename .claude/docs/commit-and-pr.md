# Commit, or commit on a branch and open a pull request

A skill that offers a commit (`/story-done`, `/prototype`, `/cut`) also offers to put that commit
on a new branch made from `main` and open a pull request for it, so the team reviews it before it
reaches `main`. `.claude/scripts/ship-pr.sh` does the git and GitHub steps; the commit itself stays
the skill's own `git commit`, so `validate-commit.sh` still checks it.

## Offering it

Before asking, run `bash .claude/scripts/ship-pr.sh check`. On `ok`, the commit question has one
more option, right after the plain commit:

- **Commit on a new branch + pull request**: "Branch `<name>` from main, commit there, push and
  open a pull request (reviewer: <the `git.pr_reviewers` logins, or "none set">)".

On `not_available` (no git, no `origin`, no `gh` or not logged in), leave the option out and say
nothing about it. The branch name is the skill's: `story/<story file name without .md>`,
`proto/<name>`, `docs/cut-<date>`.

## On that option

1. `bash .claude/scripts/ship-pr.sh branch <name>`: fetches `origin/main`, makes the branch from
   it and switches to it, the uncommitted changes coming along. The `branch` row names the branch
   (`<name>-2` when `<name>` was taken).
2. The skill's own `git add -- <paths>` and `git commit -m ...`, exactly as for a plain commit.
3. `bash .claude/scripts/ship-pr.sh open --title "<the commit subject>" --body "<one or two
   lines: what changed and the story or brief it comes from>"`: pushes the branch and opens the
   pull request against `main`, asking `git.pr_reviewers` for a review.

Say in one line what happened: the `pr` URL, the reviewers `requested`, and that the session is now
on the branch (`git switch main` to go back). A `skipped_author` reviewer is the person who opened
the pull request (GitHub refuses that request): say so in the same line. On a `failed` row, quote
it and stop: nothing after that step ran, and the commit, if made, stays on the branch.

## Configuration

`git.pr_reviewers` in `project.yaml`: GitHub logins, comma-separated (see
`.claude/docs/effects-map.md`). Unset: the pull request is opened with no reviewer.
