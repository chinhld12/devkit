# kit_default_ref <repo-dir>: the remote-tracking ref of the repo's default branch, for comparing a
# change against what the default branch ships. origin/HEAD first, then origin/main, then origin/master.
kit_default_ref() {
  local r
  r="$(git -C "$1" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null)" && { printf '%s' "$r"; return 0; }
  for r in origin/main origin/master; do
    git -C "$1" rev-parse -q --verify "$r^{commit}" >/dev/null 2>&1 && { printf '%s' "$r"; return 0; }
  done
  printf 'origin/main'
}
