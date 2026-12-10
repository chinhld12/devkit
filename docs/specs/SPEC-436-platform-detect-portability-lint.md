# Spec: Platform detection helper + portability lint
Generated: 2026-12-10
Status: VALIDATED
Lane: normal
Depth: standard (every fact is settled by the goal file and one grep over the tree)

## Problem
No single place answers "which OS am I on", and nothing stops an OS-specific idiom (`stat -f`, `sed -i`, `osascript`, `flock`) landing without a fallback. The cross-platform sub-goals need a detector, a ratchet, and a classified hit list.

## Terms
none

## Solution
### Approaches considered
- One lint script with a per-file fallback rule (chosen): cheap, bash 3.2, reuses the repo's allowlist-with-reason pattern.
- Extend `shellcheck`-style tooling: new dependency, no OS-idiom rules.
- Grep in each suite: duplicates the idiom list.

### Chosen approach + why
`lib/host/platform.sh` for detection; `lib/lint/portability.sh` with `--audit` feeding `docs/reference/platform-audit.md`. A hit passes when the file chains both forms, guards with `command -v`, or ends the line `|| true`; otherwise it must sit in `portability-allow.txt` with a class and reason.

### Extensibility & boundaries
A new idiom is one `idiom_re` arm plus one `default_class` arm. Detection and lint are independent units.

## Design
obvious: two small scripts and a doc, no data model or interface other tools depend on yet.

## Technical Design
### Interfaces (I/O contract)
- `platform.sh` executed prints `darwin|linux|wsl|windows`; sourced defines `kit_platform`, `kit_is_windows`, `kit_python`. `KIT_PLATFORM_STUB` overrides detection.
- `portability.sh [--root DIR]` exits 1 on an unallowed fallback-less hit outside tests; `--audit` prints `file:line<TAB>idiom<TAB>class`.

## Task Breakdown
### Phase 1
- [x] TASK-A: platform helper, `bash lib/host/platform.sh` prints `darwin` here and the stub values in tests
- [x] TASK-B: portability lint and allowlist, tree passes; planted bare `stat -f` fails
- [x] TASK-C: `tests/test-portability.sh` (always-on) and `docs/reference/platform-audit.md` with every hit classified

## After state
- [x] `bash lib/host/platform.sh` prints a platform name. (Today: no such script.)
- [x] `bash lib/lint/portability.sh` exits 0 on the tree; a planted `stat -f %m x` exits 1 (`bash tests/test-portability.sh`).
- [x] `docs/reference/platform-audit.md` lists every hit with a class.

## Quality requirements
none

## Acceptance Criteria (global)
- [x] All tasks pass their individual acceptance criteria
- [x] Existing macOS and ubuntu behavior is unchanged: no existing call site is edited

## Verification
`bash tests/test-portability.sh && bash tests/test-config-registry.sh && bash tests/test-pipefail-sigpipe-lint.sh && bash tests/run-all.sh --changed origin/main`

## Edge Cases
1. A `stat -f` inside a comment is ignored.
2. `sed -i.bak` (portable) is not flagged; bare `sed -i` is.
3. Tests, fixtures and `scripts/` are audited but never fail the check.

## Out of Scope
- Fixing any hit (later sub-goals); a general OS abstraction layer.

## Touches
- lib/host/**
- lib/lint/**
- tests/test-portability.sh
- tests/fixtures/portability/**
- docs/reference/platform-audit.md
- docs/verification/cross-platform-sg01.md

## Decision Log
- DEC-A: `date -r <epoch>` counts as BSD-only; audited tests are not lint-gated, rationale: test hits are mostly stubs and mutation data.

## Open questions
(none)

## Grounding
Live sample: `bash lib/lint/portability.sh --audit` yields 140 tab-separated rows over the tree. Negative control: plant `stat -f %m x` in a fixture, `lint` flags `file:2: stat`, `tests/test-portability.sh` "bare stat -f is flagged" goes red if the regex is broken.
