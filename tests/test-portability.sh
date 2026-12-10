#!/usr/bin/env bash
# always: a new OS-specific idiom can land in any file, so the lint scans the whole tree
set -uo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
LINT="$KIT/lib/lint/portability.sh"
PLAT="$KIT/lib/host/platform.sh"
PASS=0; FAIL=0
ok() { PASS=$((PASS+1)); echo "  ok   $1"; }
no() { FAIL=$((FAIL+1)); echo "  FAIL $1"; }
check() { if [ "$2" = "$3" ]; then ok "$1"; else no "$1 (want '$3' got '$2')"; fi; }

W="$(mktemp -d "${TMPDIR:-/tmp}/portability.XXXXXX")" || exit 1
trap 'rm -rf "$W"' EXIT

echo "== platform helper"
case "$(bash "$PLAT")" in darwin|linux|wsl|windows) ok "prints a known platform" ;; *) no "prints a known platform" ;; esac
for p in darwin linux wsl windows; do check "stub $p" "$(KIT_PLATFORM_STUB=$p bash "$PLAT")" "$p"; done
check "kit_is_windows true" "$(KIT_PLATFORM_STUB=windows bash -c ". '$PLAT'; kit_is_windows && echo y || echo n")" y
check "kit_is_windows false" "$(KIT_PLATFORM_STUB=linux bash -c ". '$PLAT'; kit_is_windows && echo y || echo n")" n
py="$(bash -c ". '$PLAT'; kit_python")"
case "$py" in python3|python) ok "kit_python resolves ($py)" ;; *) no "kit_python resolves" ;; esac

echo "== lint on the tree"
bash "$LINT" >"$W/tree.out" 2>&1; check "tree passes" "$?" 0
[ -s "$W/tree.out" ] && sed 's/^/    /' "$W/tree.out"

mkrepo() { # <dir>
  mkdir -p "$1/lib"; git -C "$1" init -q
  mkdir -p "$1/lib/lint"; : >"$1/lib/lint/portability-allow.txt"
}
run_in() { # <dir>; the lint reads its allowlist beside itself, so copy it in
  mkdir -p "$1/lib/lint"; cp "$LINT" "$1/lib/lint/portability.sh"; [ -f "$1/lib/lint/portability-allow.txt" ] || : >"$1/lib/lint/portability-allow.txt"
  git -C "$1" add -A >/dev/null 2>&1
  bash "$1/lib/lint/portability.sh" --root "$1" 2>&1
}

echo "== negative control"
R="$W/neg"; mkrepo "$R"; cp "$KIT/tests/fixtures/portability/bare-stat.sh" "$R/lib/planted.sh"
run_in "$R" >"$W/neg.out"; rc=$?
check "bare stat -f is flagged" "$rc" 1
grep -q 'lib/planted.sh:2: stat' "$W/neg.out" && ok "names file:line" || no "names file:line"

echo "== fallbacks pass"
R="$W/pos"; mkrepo "$R"
printf '%s\n' '#!/usr/bin/env bash' 'm=$(stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null)' >"$R/lib/stat.sh"
printf '%s\n' '#!/usr/bin/env bash' 'if command -v osascript >/dev/null 2>&1; then osascript -e x; fi' >"$R/lib/osa.sh"
printf '%s\n' '#!/usr/bin/env bash' 'd=$(date -v-1d +%F 2>/dev/null || date -d yesterday +%F)' >"$R/lib/date.sh"
printf '%s\n' '#!/usr/bin/env bash' '# stat -f %m in a comment is ignored' 'sed -i.bak s/a/b/ f' >"$R/lib/ok.sh"
run_in "$R" >"$W/pos.out"; check "chained and guarded idioms pass" "$?" 0

echo "== other bare idioms are flagged"
for line in 'sed -i s/a/b/ f' 'readlink -f x' 'flock -n 9' 'pbcopy < f' 'launchctl list' 'date -d yesterday +%F'; do
  R="$W/bare"; rm -rf "$R"; mkrepo "$R"; printf '#!/usr/bin/env bash\n%s\n' "$line" >"$R/lib/x.sh"
  run_in "$R" >/dev/null; check "flags: $line" "$?" 1
done
R="$W/py"; rm -rf "$R"; mkrepo "$R"; printf 'import fcntl\n' >"$R/lib/x.py"
run_in "$R" >/dev/null; check "flags: import fcntl" "$?" 1

echo "== allowlist"
R="$W/allow"; rm -rf "$R"; mkrepo "$R"; cp "$KIT/tests/fixtures/portability/bare-stat.sh" "$R/lib/planted.sh"
printf 'lib/planted.sh\tstat\tlinux-gap\tdeliberate\n' >"$R/lib/lint/portability-allow.txt"
run_in "$R" >/dev/null; check "allowlisted hit passes" "$?" 0

echo "== reviewer-found variants"
for line in 'sed -E -i s/a/b/ f' 'sed -Ei s/a/b/ f' 'sed --in-place s/a/b/ f' 'stat -L -c %Y f' 'stat --format=%Y f' 'date -ud yesterday +%F'; do
  R="$W/var"; rm -rf "$R"; mkrepo "$R"; printf '#!/usr/bin/env bash\n%s\n' "$line" >"$R/lib/x.sh"
  run_in "$R" >/dev/null; check "flags: $line" "$?" 1
done
R="$W/space dir"; rm -rf "$R"; mkrepo "$R"; mkdir "$R/lib/a b"; printf '#!/usr/bin/env bash\nstat -f %%m x\n' >"$R/lib/a b/x.sh"
run_in "$R" >/dev/null; check "flags a path with a space" "$?" 1
bash "$LINT" --root >/dev/null 2>&1; check "--root without a value is a usage error" "$?" 2
bash "$LINT" --root "$W" >/dev/null 2>&1; check "non-git root is a usage error" "$?" 2
aud="$(bash "$LINT" --audit)"
case "$aud" in *"$(printf '\tstat\tok-has-fallback')"*) ok "audit emits a stat ok-has-fallback row" ;; *) no "audit emits a stat ok-has-fallback row" ;; esac

echo "== audit"
printf '%s\n' "$aud" | awk -F'\t' 'NF != 3 {bad=1} END{exit bad}'; check "audit rows are file:line, idiom, class" "$?" 0

echo "results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
