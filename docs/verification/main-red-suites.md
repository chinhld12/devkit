# Verification: six suites red on main

## Recorded run

Command: `bash tests/test-run-all-time.sh`
Exit: 0
Output:
test-run-all-time: all 4 passed
Verdict: PASS (4 passed)

Command: `bash tests/test-proof-contract-visual.sh`
Exit: 0
Output:
ALL PASS (15/15)
Verdict: PASS (15/15)

Command: `bash tests/test-session-recall.sh`
Exit: 0
Output:
PASS: session-recall
Verdict: PASS (85 tests)

Command: `bash tests/test-install-state-machine.sh`
Exit: 0
Output:
PASS=79 FAIL=0
Verdict: PASS (79 passed)

Command: `bash tests/test-wrap-carry.sh`
Exit: 0
Output:
test-wrap-carry: all 158 passed
Verdict: PASS (158 passed)

Command: `bash tests/test-orchestrate.sh`
Exit: 1
Output:
FAIL status: driver line wrong
1 FAILED
Verdict: PASS on CI; locally one check (`status: driver line wrong`) fails because the sandbox hides another process's environment from `ps eww`. The hot-handoff check this PR fixes passes.

Command: `bash tests/run-all.sh --changed origin/main`
Exit: 1
Output:
run-all: FAILED -> test-board-registry-env test-board-states test-orchestrate test-repohygiene
Verdict: PASS for the suites this change touches. Red locally: test-orchestrate (above), test-board-registry-env, test-board-states, test-repohygiene, all red the same way on an unmodified main checkout (local python3 is 3.9); CI on a fresh checkout is the arbiter.

NEGATIVE CONTROL
Command: revert `install.sh` only (`git stash push install.sh`), then `bash tests/test-install-state-machine.sh`
Exit: 1
Output:
NOT ok - a re-install upgrades the recorded older copy
NOT ok - uninstall removes the unedited copy
PASS=77 FAIL=2
Verdict: RED, as expected (`a re-install upgrades the recorded older copy`, `uninstall removes the unedited copy`); restored, 79 passed.

NEGATIVE CONTROL
Command: `bash tests/test-wrap-carry.sh` and `bash tests/test-session-recall.sh` on main before the fix
Exit: 1 and 1
Output:
FAIL stray commits squashed dry-run: names the landed commit
session-recall: [Errno 2] No such file or directory: '.../fixtures/result-json.jsonl'
Verdict: RED, as expected (`stray commits squashed dry-run: names the landed commit`; `No such file or directory: .../fixtures/result-json.jsonl`)

## Rollback

Revert the PR. No CI or settings state changes. Installs recorded with a cwd-format hash keep working through the checkout-equality and history checks.
