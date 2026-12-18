#!/usr/bin/env bash
# test-run.sh — run a Godot project's gdUnit4 tests the way /smoke-check
# Phase 2 does, under a timeout, and read the result with that phase's
# exit-code ladder: the command, the timeout, the exit code, the zero-tests
# marker, and the ladder row that matched.
#
# Replaces the hand-run test command, `timeout`, exit-code reading and "looks
# like success and is not" cases.
#
# OBSERVATIONS, NOT A VERDICT (CLAUDE.md, "Helpers in .claude/scripts/"). The
# `rule` row says which row of the ladder the exit code and output fall on, in
# plain words; PASS, FAIL, NOT ASSESSED and "PASS WITH WARNINGS" stay with
# /smoke-check, which also decides what an unmatched exit code means.
#
# Usage: bash .claude/scripts/test-run.sh [godot] [options]
#   godot               the engine (any case); optional, the only one
#   --cmd COMMAND       the test command to run, instead of project.yaml's
#                       commands.test or the default
#   --exe PATH          the editor executable (default: the one commands.test
#                       names when its name says godot, else engine.path, else
#                       godot on PATH)
#   --timeout SECONDS   default 900
#   --tool T            force the timeout tool: timeout, gtimeout, perl or none (the
#                       tests use this to reach the perl and no-tool paths)
#   --log FILE          keep the runner's output here (default: a temp file); the
#                       import's output goes to FILE.pre
#   --dry-run           print what would run; run nothing
#   --root DIR          the project; defaults to the repo this script is in
#   -h, --help          this text
#
# The timeout is `timeout`, else `gtimeout`, else perl (the command in its own
# process group, which gets TERM at the timeout and KILL five seconds on, as
# coreutils timeout does), whichever exists first; the `timeout` row names it,
# or `none` when no timeout tool exists and the run is unbounded. An exit of
# 124 (timeout, gtimeout) or 142 (perl) is a timeout.
#
# Before the test run: checks addons/gdUnit4/bin/GdUnitCmdTool.gd, then runs
# the import (`--headless --path . --import`) with the editor executable,
# whether the test command is commands.test or the default. A check that fails
# runs nothing and prints why. The import has a row saying what runs, or why
# it does not, and its output goes to its own log (pre_log), so nothing it
# prints is read as the tests' output.
#
# Output: TSV, in this order (a row that cannot apply is left out).
#   engine      Godot
#   exe         <path|->  <commands.test|engine.path|path|--exe|->
#   command     <--cmd|commands.test|default>  <the command>
#   import      <command> | - <skipped: why>
#   timeout     <seconds>  <timeout|gtimeout|perl|none>
#   precheck    <what>  <present|absent>
#   import_exit <code>                                      when it ran
#   import_timed_out <yes|no>                               when it ran
#   ran         <yes|no>  <why not, or ->
#   exit        <code of the test command>
#   timed_out   <yes|no>
#   zero_tests  <yes|no>  <the marker line, or ->
#   tests       -  not sourced
#   evidence    <a line that backs the rule>
#   rule        <id>  <what that row of the ladder says>     `-` when no row fits
#   pre_log     <path>                                      when the import ran
#   log         <path>
# Rule ids: timeout, runner-unavailable, godot:no-gdunit4, godot:0, godot:0-zero,
# godot:101, godot:100, godot:105, godot:103, godot:104, godot:1, godot:1-no-import.
#
# Exit codes: 0 the helper finished (whatever the tests did: read the rows);
# 1 cannot read the root or write the log; 2 usage error; 3 unknown engine.
# It runs the project's own test command and writes under the project (the
# engine's caches); it never prompts and never edits project.yaml.
#
# bash 3.2 and BWK awk safe, no Python.

set -u
# Byte semantics for awk and sort.
LC_ALL=C
export LC_ALL

HERE="$(cd "$(dirname "$0")" && pwd)"
usage() { echo "test-run: $1 (try --help)" >&2; exit 2; }
ENGINE_ARG=""; CMD_ARG=""; EXE_ARG=""; TIMEOUT=""
LOG=""; DRY=0; ROOT_ARG=""; TOOL_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --dry-run) DRY=1; shift ;;
    --cmd|--exe|--timeout|--log|--root|--tool)
      [ $# -ge 2 ] || usage "$1 needs a value"
      case "$1" in
        --cmd) CMD_ARG="$2" ;; --exe) EXE_ARG="$2" ;; --timeout) TIMEOUT="$2" ;;
        --log) LOG="$2" ;; --root) ROOT_ARG="$2" ;; --tool) TOOL_ARG="$2" ;;
      esac
      shift 2 ;;
    -?*) usage "unknown argument: $1" ;;
    *) [ -z "$ENGINE_ARG" ] || usage "one engine only"; ENGINE_ARG="$1"; shift ;;
  esac
done
case "$(printf '%s' "${ENGINE_ARG:-godot}" | tr 'A-Z' 'a-z')" in
  godot) ENAME=Godot ;;
  *) echo "test-run: '$ENGINE_ARG' is not an engine this knows (godot)" >&2; exit 3 ;;
esac
# /smoke-check Phase 2's limit: `timeout 900` for a test run.
[ -n "$TIMEOUT" ] || TIMEOUT=900
case "$TIMEOUT" in ''|*[!0-9]*) usage "--timeout is whole seconds" ;; esac
[ "$TIMEOUT" -gt 0 ] || usage "--timeout must be above 0"

if [ -n "$ROOT_ARG" ]; then
  cd "$ROOT_ARG" 2>/dev/null || { echo "test-run: cannot read root $ROOT_ARG" >&2; exit 1; }
else
  cd "$HERE/../.." 2>/dev/null || { echo "test-run: cannot reach the repo root" >&2; exit 1; }
fi
[ -f "$HERE/yaml-get.awk" ] || { echo "test-run: $HERE/yaml-get.awk is missing" >&2; exit 1; }
yget() { [ -f project.yaml ] && YG_PATH="$1" awk -f "$HERE/yaml-get.awk" project.yaml; }

printf 'engine\t%s\n' "$ENAME"

# --- the editor executable ----------------------------------------------------
CFG_TEST=$(yget commands.test); ENGINE_PATH=$(yget engine.path)
# exe_ok P — an existing file, or a command found on PATH.
exe_ok() { [ -n "$1" ] && { [ -f "$1" ] || command -v "$1" >/dev/null 2>&1; }; }
EXE=""; EXE_SRC="-"
if [ -n "$EXE_ARG" ]; then
  EXE="$EXE_ARG"; EXE_SRC="--exe"
else
  # The executable commands.test names: its quoted path, else its first word.
  # It counts only when its file name says godot (godot, godot4,
  # Godot_v4.7-stable_win64.exe): a wrapper such as `bash run-tests.sh` is not
  # the editor, and the import would run it with the editor's flags.
  first=""
  if [ -n "$CFG_TEST" ]; then
    case "$CFG_TEST" in
      \"*) first=${CFG_TEST#\"}; first=${first%%\"*} ;;
      \'*) first=${CFG_TEST#\'}; first=${first%%\'*} ;;
      *) first=${CFG_TEST%% *} ;;
    esac
  fi
  _base=${first##*/}; _base=$(printf '%s' "${_base##*\\}" | tr 'A-Z' 'a-z')
  case "$_base" in *godot*) ;; *) first="" ;; esac
  if exe_ok "$first"; then EXE="$first"; EXE_SRC="commands.test"
  elif exe_ok "$ENGINE_PATH"; then EXE="$ENGINE_PATH"; EXE_SRC="engine.path"
  elif exe_ok godot; then EXE="godot"; EXE_SRC="path"
  fi
fi
printf 'exe\t%s\t%s\n' "${EXE:--}" "$EXE_SRC"

# --- timeout tool -------------------------------------------------------------
if [ -n "$TOOL_ARG" ]; then
  case "$TOOL_ARG" in timeout|gtimeout|perl|none) TOOL="$TOOL_ARG" ;; *) usage "--tool is timeout, gtimeout, perl or none" ;; esac
elif command -v timeout >/dev/null 2>&1; then TOOL=timeout
elif command -v gtimeout >/dev/null 2>&1; then TOOL=gtimeout
elif command -v perl >/dev/null 2>&1; then TOOL=perl
else TOOL=none; fi
# The perl fallback does what coreutils timeout does: the command runs in a
# process group of its own, and at the timeout the whole group gets TERM, then
# KILL five seconds on, so an editor that a compound command started (cd x &&
# godot ...) ends with it. It exits 142 (128 + SIGALRM's 14) on a timeout,
# else with the command's own code.
PERL_TIMEOUT='
  my $t = shift @ARGV;
  my $pid = fork;
  defined $pid or die "test-run: fork failed: $!\n";
  if ($pid == 0) { setpgrp(0, 0); exec @ARGV or exit 127; }
  setpgrp($pid, $pid);
  my $timed = 0;
  $SIG{ALRM} = sub { if ($timed++) { kill "KILL", -$pid } else { kill "TERM", -$pid; alarm 5 } };
  for my $s (qw(INT TERM HUP)) { $SIG{$s} = sub { kill $_[0], -$pid } }
  alarm $t;
  my $st = 0;
  while (1) {
    my $w = waitpid($pid, 0);
    if ($w == $pid) { $st = $?; last }
    last if $w == -1;
  }
  alarm 0;
  if ($timed) {
    for (1 .. 50) { last unless kill 0, -$pid; select(undef, undef, undef, 0.1) }
    kill "KILL", -$pid if kill 0, -$pid;
    exit 142;
  }
  exit(($st & 127) ? 128 + ($st & 127) : $st >> 8);
'
# run_timed SECONDS COMMAND — COMMAND under the timeout tool, output on stdout and stderr.
run_timed() {
  case "$TOOL" in
    timeout|gtimeout) "$TOOL" "$1" bash -c "$2" ;;
    perl) perl -e "$PERL_TIMEOUT" "$1" bash -c "$2" ;;
    *) bash -c "$2" ;;
  esac
}
# is_timeout CODE — whether CODE is the tool's timeout exit: 124 from timeout and
# gtimeout, 142 (128 + SIGALRM's 14) from the perl alarm.
is_timeout() {
  case "$TOOL" in
    timeout|gtimeout) [ "$1" = 124 ] ;;
    perl) [ "$1" = 142 ] ;;
    *) return 1 ;;
  esac
}
# --- the commands -------------------------------------------------------------
CMD="\"${EXE:-godot}\" --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode 2>&1"
CMD_SRC="default"
# commands.test and --cmd win over the default.
if [ -n "$CMD_ARG" ]; then CMD="$CMD_ARG"; CMD_SRC="--cmd"
elif [ -n "$CFG_TEST" ]; then CMD="$CFG_TEST"; CMD_SRC="commands.test"; fi
# The step before the tests: the import.
PRE_NAME=import; PRE_CMD=""; PRE_WHY=""
if [ -n "$EXE" ]; then PRE_CMD="\"$EXE\" --headless --path . --import"
else PRE_WHY="skipped: no Godot executable (--exe, commands.test, engine.path, PATH)"; fi
printf 'command\t%s\t%s\n' "$CMD_SRC" "$CMD"
if [ -n "$PRE_CMD" ]; then printf '%s\t%s\n' "$PRE_NAME" "$PRE_CMD"
else printf '%s\t-\t%s\n' "$PRE_NAME" "$PRE_WHY"; fi
printf 'timeout\t%s\t%s\n' "$TIMEOUT" "$TOOL"

# --- prechecks ----------------------------------------------------------------
ran_no() { printf 'ran\tno\t%s\n' "$2"; printf 'rule\t%s\t%s\n' "$1" "$3"; exit 0; }
if [ -f addons/gdUnit4/bin/GdUnitCmdTool.gd ]; then printf 'precheck\taddons/gdUnit4/bin/GdUnitCmdTool.gd\tpresent\n'
else
  printf 'precheck\taddons/gdUnit4/bin/GdUnitCmdTool.gd\tabsent\n'
  ran_no godot:no-gdunit4 "gdUnit4 is not installed at addons/gdUnit4/" "gdUnit4 not installed, so no runner was started"
fi

if [ -z "$EXE" ] && [ "$CMD_SRC" = default ]; then
  ran_no runner-unavailable "no editor executable (commands.test, engine.path, PATH)" "the engine executable was not found, so the tests could not be run here"
fi
if [ "$DRY" = 1 ]; then printf 'ran\tno\tdry run\n'; exit 0; fi

# --- run ----------------------------------------------------------------------
if [ -z "$LOG" ]; then
  LOG=$(mktemp "${TMPDIR:-/tmp}/test-run-XXXXXX" 2>/dev/null) || { echo "test-run: cannot create a log file" >&2; exit 1; }
fi
: > "$LOG" 2>/dev/null || { echo "test-run: cannot write the log $LOG" >&2; exit 1; }
PRE_LOG=""; PRE_CODE=""; PRE_TIMED=no
if [ -n "$PRE_CMD" ]; then
  PRE_LOG="$LOG.pre"
  : > "$PRE_LOG" 2>/dev/null || { echo "test-run: cannot write the log $PRE_LOG" >&2; exit 1; }
  run_timed "$TIMEOUT" "$PRE_CMD" > "$PRE_LOG" 2>&1
  PRE_CODE=$?
  is_timeout "$PRE_CODE" && PRE_TIMED=yes
  printf '%s_exit\t%s\n' "$PRE_NAME" "$PRE_CODE"
  printf '%s_timed_out\t%s\n' "$PRE_NAME" "$PRE_TIMED"
fi
run_timed "$TIMEOUT" "$CMD" > "$LOG" 2>&1
CODE=$?
printf 'ran\tyes\t-\n'
printf 'exit\t%s\n' "$CODE"
TIMED=no
is_timeout "$CODE" && TIMED=yes
printf 'timed_out\t%s\n' "$TIMED"

# --- read ---------------------------------------------------------------------
# first_line PATTERN — the first output line matching the extended regex, or empty.
first_line() { grep -E -m 1 "$1" "$LOG" 2>/dev/null | head -1 | tr -d '\r'; }
RULE_ID="-"; RULE_TXT="no row of the ladder fits"
set_rule() { RULE_ID="$1"; RULE_TXT="$2"; }
marker=$(first_line 'No test cases found')
if [ -n "$marker" ]; then printf 'zero_tests\tyes\t%s\n' "$marker"; else printf 'zero_tests\tno\t-\n'; fi
printf 'tests\t-\tnot sourced: the gdUnit4 summary format is not documented here\n'
case "$CODE" in
  0) if [ -n "$marker" ]; then set_rule godot:0-zero "exit 0 over zero tests: the runner found no test cases"
     else set_rule godot:0 "exit 0: every test passed"; fi ;;
  101) set_rule godot:101 "every test passed, but a test leaked nodes (orphans)"
       e=$(first_line '[Oo]rphan'); [ -n "$e" ] && printf 'evidence\t%s\n' "$e" ;;
  100) set_rule godot:100 "a test failed" ;;
  105) set_rule godot:105 "a test script does not parse" ;;
  103) set_rule godot:103 "gdUnit4 refused to run headless (--ignoreHeadlessMode missing)" ;;
  104) set_rule godot:104 "Godot is older than 4.3" ;;
  # The ladder reads exit 1 by whether the import ran first: usually it was
  # skipped (the runner needs the class cache it builds); after it, exit 1
  # is Godot's own error.
  1) if [ "$PRE_CODE" = 0 ]; then
       set_rule godot:1 "Godot's own error: GdUnitCmdTool.gd did not load after the import, so no test ran"
     else
       if [ -z "$PRE_CMD" ]; then why="skipped: no Godot executable"
       elif [ "$PRE_TIMED" = yes ]; then why="timed out"
       else why="exit $PRE_CODE"; fi
       set_rule godot:1-no-import "GdUnitCmdTool.gd did not load, so no test ran, and the import did not complete first ($why)"
     fi
     e=$(first_line 'Failed to load script'); [ -n "$e" ] && printf 'evidence\t%s\n' "$e" ;;
  126|127) set_rule runner-unavailable "the editor did not start (command not found or not executable)" ;;
esac
if [ "$TIMED" = yes ]; then set_rule timeout "the run did not complete: timed out after ${TIMEOUT}s, so nothing was verified"; fi
printf 'rule\t%s\t%s\n' "$RULE_ID" "$RULE_TXT"
[ -n "$PRE_LOG" ] && printf 'pre_log\t%s\n' "$PRE_LOG"
printf 'log\t%s\n' "$LOG"
exit 0
