#!/bin/bash
# with-timeout.sh — run a command with a time limit, on macOS too (which has no
# `timeout`). Uses GNU timeout when present, else perl (shipped with macOS).
# Usage: bash .claude/scripts/with-timeout.sh <seconds> <command> [args...]
# Exit: the command's own code; 124 when the limit was hit (as GNU timeout).
[ $# -ge 2 ] || { echo "usage: with-timeout.sh <seconds> <command> [args...]" >&2; exit 2; }
secs=$1; shift
case "$secs" in ''|*[!0-9]*) echo "seconds must be a number" >&2; exit 2 ;; esac
if command -v timeout >/dev/null 2>&1; then exec timeout "$secs" "$@"; fi
if command -v gtimeout >/dev/null 2>&1; then exec gtimeout "$secs" "$@"; fi
exec perl -e '
  my $s = shift; my $pid = fork();
  if ($pid == 0) { setpgrp(0, 0); exec @ARGV or exit 127 }
  local $SIG{ALRM} = sub { kill "TERM", -$pid; sleep 2; kill "KILL", -$pid; exit 124 };
  alarm $s; waitpid($pid, 0); alarm 0;
  exit($? & 127 ? 128 + ($? & 127) : $? >> 8);
' "$secs" "$@"
