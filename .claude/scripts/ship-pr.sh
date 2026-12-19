#!/usr/bin/env bash
# ship-pr.sh — the "commit on a new branch and open a pull request" option a skill offers
# next to its plain commit. Three steps, the commit itself staying in the skill between
# them (a visible `git commit`, so validate-commit.sh still checks it):
#
#   check                      can a pull request be opened here? (asked before offering it)
#   branch <name> [--base B]   fetch origin, make <name> from origin/B and switch to it; the
#                              uncommitted changes come along. <name> taken: <name>-2, -3...
#   open --title T [--body B] [--base B] [--reviewer R]...
#                              push the current branch to origin and open the pull request
#                              against B, asking the reviewers for a review
#
# Reviewers: every --reviewer, else `git.pr_reviewers` in project.yaml (GitHub logins,
# comma-separated, e.g. `pr_reviewers: "tienedev"` under `git:`). GitHub refuses a review
# request to the pull request's author, so the logged-in gh user is left out (row
# reviewer skipped_author).
#
# Usage: bash .claude/scripts/ship-pr.sh check|branch|open ... [--root DIR]
#   --base B    the branch to start from and merge into; default main
#   --root DIR  the project; defaults to the repo this script is in
#   -h, --help  this text
#
# Output: TSV.
#   ok            <what>                 check: a PR can be opened (git, origin, gh logged in)
#   not_available <why>                  check: why not (exit 3)
#   branch        <name> <from>          branch: made and switched to
#   pushed        <branch>               open: on origin
#   pr            <url>                  open: the pull request
#   reviewer      <login> <requested|skipped_author>
#   no_reviewer   -                      open: none configured
#   failed        <step> <what it printed, one line>   (exit 1)
#
# Exit codes: 0 done; 1 a git or gh step failed (nothing after it ran); 2 usage error;
# 3 not available. bash 3.2 safe.

set -u
LC_ALL=C
export LC_ALL

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"

usage() { sed -n '2,33p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }
one_line() { tr '\n\t' '  ' | sed 's/  */ /g; s/ $//' | cut -c1-300; }
fail() { printf 'failed\t%s\t%s\n' "$1" "$(printf '%s' "$2" | one_line)"; exit 1; }

[ $# -ge 1 ] || { usage >&2; exit 2; }
CMD="$1"; shift
case "$CMD" in -h|--help) usage; exit 0 ;; check|branch|open) ;; *) usage >&2; exit 2 ;; esac

BASE=main; NAME=""; TITLE=""; BODY=""; REVIEWERS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base) BASE="${2:-}"; shift 2 ;;
    --root) ROOT="${2:-}"; shift 2 ;;
    --title) TITLE="${2:-}"; shift 2 ;;
    --body) BODY="${2:-}"; shift 2 ;;
    --reviewer) REVIEWERS="$REVIEWERS${REVIEWERS:+,}${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "ship-pr: unknown option $1" >&2; exit 2 ;;
    *) [ -z "$NAME" ] && [ "$CMD" = branch ] && { NAME="$1"; shift; continue; }
       echo "ship-pr: unexpected argument $1" >&2; exit 2 ;;
  esac
done
[ -n "$BASE" ] || { echo "ship-pr: --base needs a value" >&2; exit 2; }
cd "$ROOT" 2>/dev/null || { echo "ship-pr: no such root $ROOT" >&2; exit 2; }

available() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { printf 'not_available\tno git here\n'; exit 3; }
  git remote get-url origin >/dev/null 2>&1 || { printf 'not_available\tno origin remote\n'; exit 3; }
  command -v gh >/dev/null 2>&1 || { printf 'not_available\tgh (GitHub CLI) is not installed\n'; exit 3; }
  gh auth status >/dev/null 2>&1 || { printf 'not_available\tgh is not logged in (gh auth login)\n'; exit 3; }
}

case "$CMD" in
  check)
    available
    printf 'ok\tbranch from origin/%s and open a pull request\n' "$BASE"
    ;;

  branch)
    [ -n "$NAME" ] || { echo "ship-pr: branch needs a name" >&2; exit 2; }
    git check-ref-format --branch "$NAME" >/dev/null 2>&1 || { echo "ship-pr: '$NAME' is not a valid branch name" >&2; exit 2; }
    available
    out=$(git fetch origin "$BASE" 2>&1) || fail fetch "$out"
    try="$NAME"; n=2
    while git show-ref --verify --quiet "refs/heads/$try" || git show-ref --verify --quiet "refs/remotes/origin/$try"; do
      try="$NAME-$n"; n=$((n + 1))
    done
    # Uncommitted changes come along; git refuses (and changes nothing) when one of them
    # touches a file that differs between HEAD and origin/BASE.
    out=$(git switch --no-track -c "$try" "origin/$BASE" 2>&1) || fail switch "$out"
    printf 'branch\t%s\torigin/%s\n' "$try" "$BASE"
    ;;

  open)
    [ -n "$TITLE" ] || { echo "ship-pr: open needs --title" >&2; exit 2; }
    available
    cur=$(git symbolic-ref --short -q HEAD) || fail push "detached HEAD: no branch to push"
    case "$cur" in "$BASE"|main|master|release/*) fail push "on $cur: run branch first, a pull request needs its own branch" ;; esac
    out=$(git push -u origin "$cur" 2>&1) || fail push "$out"
    printf 'pushed\t%s\n' "$cur"

    if [ -z "$REVIEWERS" ] && [ -f project.yaml ]; then
      REVIEWERS=$(YG_PATH=git.pr_reviewers awk -f "$HERE/yaml-get.awk" project.yaml)
    fi
    me=$(gh api user -q .login 2>/dev/null || true)
    keep=""; rows=""
    for r in $(printf '%s' "$REVIEWERS" | tr ',[]"' '    '); do
      r="${r#@}"
      [ -n "$r" ] || continue
      if [ -n "$me" ] && [ "$(printf '%s' "$r" | tr 'A-Z' 'a-z')" = "$(printf '%s' "$me" | tr 'A-Z' 'a-z')" ]; then
        rows="$rows$(printf 'reviewer\t%s\tskipped_author' "$r")
"
      else
        keep="$keep${keep:+,}$r"
        rows="$rows$(printf 'reviewer\t%s\trequested' "$r")
"
      fi
    done

    set -- --base "$BASE" --head "$cur" --title "$TITLE" --body "${BODY:-$TITLE}"
    [ -n "$keep" ] && set -- "$@" --reviewer "$keep"
    out=$(gh pr create "$@" 2>&1) || fail pr "$out"
    printf 'pr\t%s\n' "$(printf '%s\n' "$out" | grep -Eo 'https://[^ ]+/pull/[0-9]+' | tail -1)"
    if [ -n "$rows" ]; then printf '%s' "$rows"; else printf 'no_reviewer\t-\n'; fi
    ;;
esac
exit 0
