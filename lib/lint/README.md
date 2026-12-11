# lint

Enumerates scattered spec/task/ADR/ticket ids that live outside their three sanctioned homes
(CONTRIBUTING.md "Where an ID may appear"). One script, `scattered-ids.sh`: print every hit, or
just a count.

## Use

```bash
bash lib/lint/scattered-ids.sh --zone hooks              # every hit in hooks/*.sh
bash lib/lint/scattered-ids.sh --zone commands --count    # just the count
bash lib/lint/scattered-ids.sh --all                      # every named zone
```

Exit 0 always: this is an enumerator, not a pass/fail gate. `tests/test-no-scattered-ids.sh`
decides which zones must come back empty and fails the suite when one does not.

## Zones

| Zone | Files scanned |
|---|---|
| `hooks` | `hooks/*.sh` |
| `bin` | `bin/*` |
| `skills` | `skills/*/SKILL.md` |
| `agents` | `agents/*.md` |
| `commands` | `commands/*.md` |
| `lib` | `lib/**/*.sh`, `lib/**/*.py` (nested `tests/` excluded) |
| `docs-specs` | `docs/specs/*.md` |

Adding a zone is a new `case` arm in `zone_files()`, nothing else.

## Exemptions

On top of the census pipeline's own exclusions, a hit is dropped when it is:

- an own-number header (the id also names the file itself)
- a frontmatter/key line (`Relates-to:`, `Backlog:`, `id:`, `generated-by:`)
- a provenance footer (`<!-- provenance: ... -->` in markdown, `# provenance: ...` in shell/python)
- a board-row table line (`| ID-nnn | ... |`)
- a dated log line (`YYYY-MM-DD ...` or a `## YYYY-MM-DD` heading)
- a `tool.toml` `board = [...]` array
- anything under a `tests/` or `fixtures/` directory
- `docs/verification/gauntlet/**`, `docs/reference/FEATURES.md`, `CHANGELOG.md`
- `lib/board/board-run.sh`'s two heredoc lines that emit the literal `SG-01` sub-goal
  (it always scaffolds exactly one sub-goal, so `SG-01` there is the real generated
  value, not a scattered reference; per-file exemption in `is_exempt()`)
- `lib/lint/scattered-ids.sh` itself: it documents the exemptions above by quoting
  the ids as data, same reasoning `tests/test-no-personal-paths.sh` uses to skip
  its own file

Full contract: `SPEC.md`.

## Who calls this

`tests/test-no-scattered-ids.sh` (zones 3 onward). `docs/patterns/audit-loop.md`'s "loop
bridge" asks every audit-loop instance for a reproducible item-enumeration command; this is
that command for the scattered-id cleanup.

## portability.sh

Flags OS-specific idioms used without a fallback: bare `stat -f`/`stat -c`, `date -j`/`-v`/`-r`/`-d`, `sed -i`, `osascript`, `pbcopy`, `launchctl`, `flock`, `readlink -f`, Python `import fcntl`.

```bash
bash lib/lint/portability.sh            # exit 1 on a fallback-less hit outside tests
bash lib/lint/portability.sh --audit    # every hit: file:line, idiom, class (feeds docs/reference/platform-audit.md)
```

A hit passes when the file chains both forms (`stat -c ... || stat -f ...`), guards the tool with `command -v`, or ends the line in `|| true`. A deliberately single-OS or not-yet-ported site goes in `portability-allow.txt` as `path<TAB>idiom<TAB>class<TAB>reason`. Tests, fixtures and `scripts/` are listed by `--audit` but never fail the check. `tests/test-portability.sh` runs it on every diff.
