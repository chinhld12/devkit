#!/usr/bin/env bash
# portability.sh -- flag OS-specific idioms used without a fallback.
#   portability.sh [--root DIR]            fail (exit 1) on an unallowed, fallback-less hit outside tests
#   portability.sh --audit [--root DIR]    print every hit as file:line<TAB>idiom<TAB>class, tests included
# class: ok-has-fallback | linux-gap | windows-gap | macos-gap | single-os (from portability-allow.txt)
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
MODE=check
while [ $# -gt 0 ]; do
  case "$1" in
    --audit) MODE=audit ;;
    --root) [ $# -ge 2 ] || { echo "portability: --root needs a directory" >&2; exit 2; }; ROOT="$2"; shift ;;
    *) echo "usage: portability.sh [--audit] [--root DIR]" >&2; exit 2 ;;
  esac
  shift
done
ALLOW="$HERE/portability-allow.txt"
cd "$ROOT" 2>/dev/null && git rev-parse --git-dir >/dev/null 2>&1 || { echo "portability: $ROOT is not a git checkout" >&2; exit 2; }

IDIOMS="stat date sed-i osascript pbcopy launchctl flock readlink-f fcntl"

idiom_re() {
  case "$1" in
    stat) echo '(^|[^[:alnum:]_.-])stat( +-[A-Za-z]+)* +(-[cf]|--format|--printf)' ;;
    date) echo '(^|[^[:alnum:]_.-])date( +-[A-Za-z]+)* +-[A-Za-z]*[jvrd]' ;;
    sed-i) echo '(^|[^[:alnum:]_.-])sed( +-[A-Za-z]+)* +(-[A-Za-z]*i([[:space:]]|$)|--in-place)' ;;
    readlink-f) echo '(^|[^[:alnum:]_.-])readlink +-f' ;;
    fcntl) echo '^[[:space:]]*(import +([A-Za-z_, ]*, *)?fcntl|from +fcntl)' ;;
    *) echo "(^|[^[:alnum:]_./-])$1([[:space:]]|\$)" ;;
  esac
}

file_has() { [ -n "$(grep -vE '^[[:space:]]*#' "$1" | grep -E "$2")" ]; }

has_fallback() { # <file> <idiom> <line-text>
  local f="$1" i="$2" t="$3"
  case "$i" in
    stat) file_has "$f" 'stat( +-[A-Za-z]+)* +(-c|--format|--printf)' && file_has "$f" 'stat( +-[A-Za-z]+)* +-f' ;;
    date) file_has "$f" 'date( +-[A-Za-z]+)* +-[A-Za-z]*d' && file_has "$f" 'date( +-[A-Za-z]+)* +-[A-Za-z]*[jvr]' ;;
    sed-i|readlink-f|fcntl) return 1 ;;
    *)
      case "$t" in *'|| true'*|*'|| :'*) return 0 ;; esac
      file_has "$f" "(command +-v|which|type) +$i( |\$|[);])" ;;
  esac
}

default_class() { # <idiom> <line-text>
  case "$1" in
    stat) case "$2" in *' -c'*|*--format*|*--printf*) echo macos-gap ;; *) echo linux-gap ;; esac ;;
    date) if printf '%s' "$2" | grep -qE 'date( +-[A-Za-z]+)* +-[A-Za-z]*d'; then echo macos-gap; else echo linux-gap; fi ;;
    osascript|pbcopy|launchctl) echo linux-gap ;;
    flock|readlink-f|sed-i) echo macos-gap ;;
    fcntl) echo windows-gap ;;
  esac
}

allow_class() { # <file> <idiom>
  awk -F'\t' -v f="$1" -v i="$2" '/^#/ || NF < 4 {next} $1 == f && $2 == i {print $3; exit}' "$ALLOW" 2>/dev/null
}

in_tests() { case "$1" in tests/*|*/tests/*|*/fixtures/*|scripts/*|.repokit/*) return 0 ;; esac; return 1; }

PREFILTER='stat |date |sed |osascript|pbcopy|launchctl|flock|readlink|fcntl'

files() {
  git ls-files -co --exclude-standard -z 2>/dev/null | while IFS= read -r -d '' f; do
    [ -f "$f" ] && [ ! -L "$f" ] || continue
    case "$f" in
      *.sh|*.py|bin/*|hooks/*) printf '%s\0' "$f" ;;
    esac
  done | xargs -0 grep -lIE -- "$PREFILTER" 2>/dev/null | while IFS= read -r f; do
    case "$f" in
      *.sh|*.py) echo "$f" ;;
      *) first="$(head -1 "$f")"; case "$first" in '#!'*sh*|'#!'*python*) echo "$f" ;; esac ;;
    esac
  done
}

fail=0
while IFS= read -r f; do
  case "$f" in lib/lint/portability.sh|tests/test-portability.sh|tests/fixtures/portability/*) continue ;; esac
  for i in $IDIOMS; do
    case "$f:$i" in *.py:stat|*.py:date|*.py:sed-i|*.py:readlink-f|*.py:flock) continue ;; *.sh:fcntl) continue ;; esac
    re="$(idiom_re "$i")"
    hits="$(grep -nE "$re" "$f" 2>/dev/null | grep -vE '^[0-9]+:[[:space:]]*#' | grep -vE "command +-v +$i")" || true
    [ -n "$hits" ] || continue
    while IFS= read -r h; do
      n="${h%%:*}"; t="${h#*:}"
      if has_fallback "$f" "$i" "$t"; then cls=ok-has-fallback
      else
        cls="$(allow_class "$f" "$i")"
        if [ -z "$cls" ]; then
          cls="$(default_class "$i" "$t")"
          if [ "$MODE" = check ] && ! in_tests "$f"; then
            echo "portability: $f:$n: $i without fallback (add one, or list it in lib/lint/portability-allow.txt with a reason)" >&2
            fail=1
          fi
        fi
      fi
      [ "$MODE" = audit ] && printf '%s:%s\t%s\t%s\n' "$f" "$n" "$i" "$cls"
    done <<EOH
$hits
EOH
  done
done < <(files)
exit "$fail"
