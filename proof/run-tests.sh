#!/usr/bin/env bash
# Runs every Godot test of the proof games and of the shelf, a few at a time.  proof/run-tests.sh [words in the path] ...
# Code of others in the addons/ of a project is left out. A test passes only if it prints "RESULT: PASS" and no FAIL or engine error, even when Godot exits with 0.
set -u
cd "$(dirname "$0")" || exit 2
jobs=${JOBS:-4}
mapfile -t tests < <(find . ../shelf -path '*/.godot' -prune -o -name 'test_*.gd' ! -name 'test_kit.gd' -print | grep -vE '^\.\.?/[^/]+/addons/' | sort)
picked=()
for t in "${tests[@]}"; do
  if [ $# -eq 0 ]; then picked+=("$t"); else for w in "$@"; do [[ $t == *$w* ]] && picked+=("$t") && break; done; fi
done
[ ${#picked[@]} -eq 0 ] && { echo "no test matches: $*"; exit 2; }
for p in $(printf '%s\n' "${picked[@]}" | cut -d/ -f1-2 | sort -u); do      # ./arcade, ../shelf
  (cd "$p" && godot --headless --import 2>&1 | grep -E 'SCRIPT ERROR|Parse Error' && exit 1; exit 0) || { echo "import failed: $p"; exit 1; }
done
one() {
  local project rest log
  project=$(cut -d/ -f1-2 <<<"$1"); rest=${1#"$project"/}; log=$(mktemp)
  (cd "$project" && timeout "${LIMIT:-300}" godot --headless --fixed-fps 60 -s "$rest") >"$log" 2>&1
  local code=$?
  if [ $code -eq 0 ] && grep -q '^RESULT: PASS' "$log" && ! grep -qE '^FAIL:|SCRIPT ERROR|Parse Error|^ERROR' "$log"; then
    echo "ok   $1  $(grep -c '^PASS:' "$log") checks"; grep -E '^NOT CHECKED|^MEASURED' "$log"; rm -f "$log"
  else
    echo "FAIL $1 (exit $code)"; grep -E '^FAIL:|SCRIPT ERROR|Parse Error|^ERROR|^RESULT' -A2 "$log" | head -40; rm -f "$log"; return 1
  fi
}
export -f one
# These measure time, or need the whole machine to finish within the limit: with the others beside them they fail although nothing is wrong. They run
# one at a time, after the rest. Their limits and checks are the same.
ALONE='/test_arena_online\.gd$|/test_pnt_skin\.gd$|/test_from_remi\.gd$|/test_kits_alone[a-z_]*\.gd$|/test_starters[a-z_]*\.gd$|/test_copy\.gd$|shelf/tests/test_add\.gd$'
mapfile -t first < <(printf '%s\n' "${picked[@]}" | grep -vE "$ALONE")
mapfile -t later < <(printf '%s\n' "${picked[@]}" | grep -E "$ALONE")
code=0
[ ${#first[@]} -eq 0 ] || printf '%s\0' "${first[@]}" | xargs -0 -P "$jobs" -I{} bash -c 'one "$1"' _ {} || code=1
[ ${#later[@]} -eq 0 ] || printf '%s\0' "${later[@]}" | xargs -0 -P 1 -I{} bash -c 'one "$1"' _ {} || code=1
[ $code -eq 0 ] && echo "ALL PASS: ${#picked[@]} test files" || echo "SOME FAILED"
exit $code
