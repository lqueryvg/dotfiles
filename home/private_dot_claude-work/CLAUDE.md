Run `/jspec` at the start of every session.

## GitHub Actions — merge queue failures
When a CI failure occurs on a merge queue run (branch prefix: `gh-readonly-queue/main/...`), advise re-merging the PR — do NOT use `gh run rerun`.

Why: merge queue runs execute against a synthetic merge commit that combines the PR with the current queue head. Re-running reuses that same stale context; if the queue has advanced or the entry has been invalidated, the re-run may silently succeed against the wrong base or fail in a misleading way. Re-merging creates a fresh queue entry against the correct current base. Re-runs are only unsafe in this specific merge-queue context — for normal branch/PR runs, `gh run rerun` is fine.
