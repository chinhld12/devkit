# Platform audit

Every OS-specific idiom the portability lint finds, classified. Regenerate the rows with `bash lib/lint/portability.sh --audit` (columns: `file:line`, idiom, class). The lint fails the tree only for code outside tests; test hits are listed so the Linux and Windows sub-goals can work from them. The lint's own test and fixture are not scanned.

| Class | Meaning |
|---|---|
| ok-has-fallback | a fallback or guard exists in the file (chained `stat -c`/`stat -f`, `command -v` guard, `|| true`) |
| linux-gap | BSD-only form with no GNU fallback; breaks on Linux |
| macos-gap | GNU-only form with no BSD fallback (tests only) |
| windows-gap | has no Windows (Git Bash) equivalent; needs a port |
| single-os | deliberately one OS, allowlisted in `lib/lint/portability-allow.txt` with a reason |

`ok-has-fallback` is judged on macOS and Linux. Git Bash has GNU `stat`/`date`/`readlink` but no `flock`, `launchctl`, `osascript` or `pbcopy`; the guarded flock rows degrade to the lockf/perl/none branch there, and the Windows sub-goals verify that branch. The fallback test is per file, not per line.

## Summary

| Scope | ok-has-fallback | linux-gap | macos-gap | windows-gap | single-os |
|---|---|---|---|---|---|
| code | 48 | 1 | 0 | 5 | 5 |
| tests | 49 | 11 | 21 | 0 | 0 |

## Code gaps (non-ok, outside tests)

| file:line | idiom | class |
|---|---|---|
| `hooks/harvest_lib.py:15` | fcntl | windows-gap |
| `hooks/harvest_sweep.py:27` | fcntl | windows-gap |
| `lib/adapters/reminders/reminders.py:1` | osascript | single-os |
| `lib/adapters/reminders/reminders.py:147` | osascript | single-os |
| `lib/adapters/reminders/reminders.py:150` | osascript | single-os |
| `lib/queue/orchestrate.sh:1665` | osascript | single-os |
| `lib/queue/orchestrate.sh:1666` | osascript | single-os |
| `lib/reflect/staging-format.py:37` | fcntl | windows-gap |
| `lib/repohygiene/repohygiene.sh:209` | date | linux-gap |
| `lib/sync/backlog_sync.py:18` | fcntl | windows-gap |
| `lib/sync/sync_core.py:14` | fcntl | windows-gap |

## Test gaps (non-ok, in tests)

| file:line | idiom | class |
|---|---|---|
| `lib/adapters/tests/test_reminders.py:1` | osascript | linux-gap |
| `tests/test-attempt-state-race.sh:80` | flock | macos-gap |
| `tests/test-gate-outcome.sh:164` | sed-i | macos-gap |
| `tests/test-gate-outcome.sh:164` | stat | linux-gap |
| `tests/test-goal-lock.sh:78` | flock | macos-gap |
| `tests/test-goal-lock.sh:252` | flock | macos-gap |
| `tests/test-goal-lock.sh:254` | flock | macos-gap |
| `tests/test-goal-lock.sh:278` | flock | macos-gap |
| `tests/test-goal-lock.sh:290` | flock | macos-gap |
| `tests/test-goal-lock.sh:354` | flock | macos-gap |
| `tests/test-goal-registry-race.sh:104` | flock | macos-gap |
| `tests/test-harvest-sweep.sh:4050` | launchctl | linux-gap |
| `tests/test-hook-parity-lib.sh:109` | stat | macos-gap |
| `tests/test-hook-util.sh:26` | stat | macos-gap |
| `tests/test-hooks.sh:829` | sed-i | macos-gap |
| `tests/test-hooks.sh:2843` | osascript | linux-gap |
| `tests/test-redteam-gate.sh:240` | sed-i | macos-gap |
| `tests/test-redteam-gate.sh:240` | stat | linux-gap |
| `tests/test-spec-next-spent.sh:74` | flock | macos-gap |
| `tests/test-spec-next-spent.sh:608` | flock | macos-gap |
| `tests/test-spec-next-spent.sh:613` | flock | macos-gap |
| `tests/test-spec-next-spent.sh:614` | flock | macos-gap |
| `tests/test-spec-reserve.sh:58` | flock | macos-gap |
| `tests/test-spec-reserve.sh:264` | flock | macos-gap |
| `tests/test-spec-reserve.sh:271` | flock | macos-gap |
| `tests/test-spec-reserve.sh:272` | flock | macos-gap |
| `tests/test-sync-characterize.sh:60` | osascript | linux-gap |
| `tests/test-sync-cron-install.sh:73` | launchctl | linux-gap |
| `tests/test-sync-cron-install.sh:93` | launchctl | linux-gap |
| `tests/test-sync-cron-install.sh:94` | launchctl | linux-gap |
| `tests/test-sync-cron-install.sh:95` | launchctl | linux-gap |
| `tests/test-sync-cron-install.sh:124` | launchctl | linux-gap |

## Code: ok-has-fallback

| file | idiom | lines |
|---|---|---|
| `hooks/harvest.sh` | flock | 180 |
| `hooks/notification.sh` | osascript | 26 |
| `install.sh` | stat | 127, 753, 755 |
| `lib/adopt.sh` | stat | 360 |
| `lib/audit/audit.sh` | date | 141 |
| `lib/board/backlog.sh` | stat | 223 |
| `lib/board/board-lib.sh` | date | 96, 97 |
| `lib/board/board.sh` | pbcopy | 576 |
| `lib/board/work.sh` | stat | 205, 206 |
| `lib/config/data.sh` | stat | 33 |
| `lib/gate/gate-ledger.sh` | date | 1416, 1417, 1419 |
| `lib/gate/ledger-key.sh` | stat | 39 |
| `lib/goal/goal-lock.sh` | flock | 8, 16, 32 |
| `lib/mega/mega.sh` | stat | 756 |
| `lib/queue/orchestrate.sh` | stat | 335, 1059 |
| `lib/queue/queue.sh` | stat | 203 |
| `lib/reflect/hook-util.sh` | stat | 11, 12 |
| `lib/reflect/weekend-batch.sh` | date | 61, 62, 64 |
| `lib/repohygiene/repohygiene.sh` | stat | 68, 70, 71 |
| `lib/session/handoffs.sh` | stat | 216, 217 |
| `lib/skill-curator/lib/curate.sh` | stat | 28, 29 |
| `lib/skill-curator/lib/surface.sh` | date | 39 |
| `lib/spec/spec-next.sh` | date | 92, 93 |
| `lib/sync/sweep/board-digest.sh` | flock | 175 |
| `lib/telemetry/egress-fail.sh` | date | 36 |
| `lib/wrap/wrap-common.sh` | stat | 371, 373 |
| `lib/wrap/wrap-sweep.sh` | stat | 100, 101 |
| `lib/wrap/wrap-sweep.sh` | flock | 177, 179 |

## Tests: ok-has-fallback

| file | idiom | lines |
|---|---|---|
| `lib/session/tests/test-handoffs.sh` | date | 20, 21, 23 |
| `tests/fixtures/harvest-sweep/stub-codex.sh` | stat | 24 |
| `tests/lib/hook-parity.sh` | date | 83 |
| `tests/test-adopt.sh` | stat | 827, 829 |
| `tests/test-attempt-state-race.sh` | stat | 50, 51 |
| `tests/test-batch-debt-warn.sh` | date | 51, 52 |
| `tests/test-board-brief.sh` | date | 61 |
| `tests/test-board-health.sh` | stat | 138 |
| `tests/test-board-health.sh` | date | 366 |
| `tests/test-board-hermes.sh` | stat | 142 |
| `tests/test-board-lock-required.sh` | stat | 90 |
| `tests/test-board-promote.sh` | date | 133, 134, 136 |
| `tests/test-board-sweep-post.sh` | stat | 134 |
| `tests/test-board-work.sh` | date | 65 |
| `tests/test-gate-ledger-check-cache.sh` | stat | 56, 221 |
| `tests/test-gate-ledger-report.sh` | date | 63 |
| `tests/test-gate-outcome.sh` | date | 164 |
| `tests/test-goal-lock.sh` | stat | 50, 51 |
| `tests/test-goal-registry-race.sh` | stat | 66, 67 |
| `tests/test-grill-conditioning.sh` | date | 143 |
| `tests/test-hook-parity-lib.sh` | date | 109 |
| `tests/test-hook-util.sh` | date | 26 |
| `tests/test-install-fixes.sh` | stat | 18 |
| `tests/test-install-state-machine.sh` | stat | 55 |
| `tests/test-mega-review.sh` | date | 206 |
| `tests/test-mega-tick.sh` | stat | 143 |
| `tests/test-redteam-gate.sh` | date | 240 |
| `tests/test-reflect-drain.sh` | date | 40, 41, 43 |
| `tests/test-spec-reserve.sh` | flock | 269 |
| `tests/test-staging-one-writer.sh` | date | 69, 127 |
| `tests/test-staging-one-writer.sh` | stat | 206 |
| `tests/test-weekend-batch.sh` | date | 57, 58, 60 |
| `tests/test-wrap-session.sh` | stat | 98, 102 |
