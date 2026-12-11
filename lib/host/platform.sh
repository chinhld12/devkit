#!/usr/bin/env bash
# platform.sh -- the one place that answers "which OS am I on".
# Executed: prints darwin | linux | wsl | windows. Sourced: defines kit_platform, kit_is_windows, kit_python.
# windows = Git Bash / MSYS / Cygwin. KIT_PLATFORM_STUB=<name> overrides detection for tests.

kit_platform() {
  local s v
  if [ -n "${KIT_PLATFORM_STUB:-}" ]; then printf '%s\n' "$KIT_PLATFORM_STUB"; return 0; fi
  s="$(uname -s 2>/dev/null)"
  case "$s" in
    Darwin) echo darwin ;;
    MINGW*|MSYS*|CYGWIN*) echo windows ;;
    Linux)
      v="$(cat /proc/sys/kernel/osrelease 2>/dev/null)"
      case "$v" in
        *[Mm]icrosoft*|*WSL*) echo wsl ;;
        *) echo linux ;;
      esac ;;
    *) echo linux ;;
  esac
}

kit_is_windows() { [ "$(kit_platform)" = windows ]; }

kit_python() {
  local c
  for c in python3 python; do
    if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0] >= 3 else 1)' >/dev/null 2>&1; then
      echo "$c"; return 0
    fi
  done
  return 1
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then kit_platform; fi
