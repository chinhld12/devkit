# Verification: platform detection helper + portability lint

## Recorded run

Command: `bash lib/host/platform.sh`
Exit: 0
Verdict: PASS (prints `darwin` locally; ubuntu CI prints `linux`, proven by the CI job)

Command: `bash tests/test-portability.sh`
Exit: 0
Verdict: PASS (31 passed, 0 failed: stub values, tree clean, planted bare `stat -f` flagged, flag-order variants, path with a space, allowlist, audit shape)

Command: `bash lib/lint/portability.sh`
Exit: 0
Verdict: PASS (tree clean)

Command: `bash tests/test-config-registry.sh && bash tests/test-pipefail-sigpipe-lint.sh && bash tests/test-bash32-parse.sh`
Exit: 0
Verdict: PASS

Command: `bash tests/run-all.sh --changed origin/main`
Exit: 1
Verdict: PASS for every suite this change touches (test-portability, test-config-registry, test-pipefail-sigpipe-lint, test-host-*, test-no-scattered-ids, test-no-personal-paths, test-bash32-parse). The 9 red suites (agent-text-links, board-registry-env, board-states, contributor-contract, kit-contract, lint-scattered-ids, meta-docs-registry, meta-plugin-hooks, meta-vmodel-dispatch, proof-capture-route) also fail on an unmodified origin/main checkout in this clone (files committed without the exec bit, stale FEATURES.md); CI on a fresh checkout is the arbiter.

NEGATIVE CONTROL
Command: plant `m="$(stat -f %m x)"` in `lib/planted-nc.sh`, then `bash lib/lint/portability.sh` and `bash tests/test-portability.sh`
Exit: 1 and 1
Verdict: RED as required (`portability: lib/planted-nc.sh:2: stat without fallback`); file removed, lint back to exit 0.

Coverage delta: suites newly passing per OS: test-portability on darwin (local) and ubuntu (CI); no other suite changes status.

## Rollback

Revert the PR. No CI or settings state changes; `KIT_PLATFORM_STUB` is a test-only env var with a registry row that reverts with it.

## Not proven

- `linux` / `wsl` / `windows` output of `platform.sh` outside the stub; ubuntu is proven by CI only, WSL and Git Bash by later sub-goals.
- The per-file fallback rule can excuse a bare idiom elsewhere in a file that also holds a fallback.
- The lint scans `*.sh`, `*.py`, `bin/*`, `hooks/*`; workflow YAML and Makefiles are not scanned.
