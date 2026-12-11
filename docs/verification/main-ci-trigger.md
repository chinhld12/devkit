# Verification: full CI on push to main; default diff base follows the default branch

## Recorded run

Command: `bash tests/run-all.sh --changed --list | wc -l` on this branch (no base given)
Exit: 0
Output:
58
Verdict: PASS (the diff against origin/main picks the changed files' suites, e.g. test-mutation-smoke, test-run-all-changed)

Command: `bash tests/test-run-all-changed.sh && bash tests/test-mutation-smoke.sh && bash tests/test-run-all-time.sh`
Exit: 0
Output:
test-run-all-changed: all 15 passed
TOTAL: 32   PASS: 32   FAIL: 0
test-run-all-time: all 4 passed
Verdict: PASS

NEGATIVE CONTROL
Command: main's `tests/run-all.sh` swapped in, then `bash tests/run-all.sh --changed --list | wc -l`
Exit: 0
Output:
34
Verdict: RED, as expected (no origin/master, so the base fell back to HEAD and only the always-on lints were picked)

The workflow trigger (`push: branches: [main]`) is proven by the first push to main after merge starting a full 5-shard run.

## Rollback

Revert the PR. No state changes.
