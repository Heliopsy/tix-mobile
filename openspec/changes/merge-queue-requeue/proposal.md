# Proposal

## Why

When no hosted macOS runner picks up a build job, GitHub cancels it after about 15 minutes ("The job was not
acquired by Runner of type hosted even after multiple attempts"), `CI ok` fails, and the merge queue drops the
pull request. `CI retry` reruns such failures on pull requests and `main`, but skipped merge-queue runs, because
a rerun cannot bring the entry back. Every drop needed a person to enqueue the pull request again; #214 took four
attempts, #215, #187, #184 and #205 two or three each.

## What Changes

- `CI retry` judges a failed run once, in one job, and either reruns it (pull request, push) or, for a
  merge-queue run, enqueues the dropped pull request again.
- The re-queue happens only after the queue removed the entry for failed checks, while the pull request is open,
  not a draft, not queued and has no new commits, at most twice per head commit, and leaves a comment.
- It enqueues with the release GitHub App's token, since a `GITHUB_TOKEN` enqueue starts no `merge_group` run.
  Without the App the comment asks for a manual re-queue.

## Impact

- Capabilities: `ci-recovery` (new).
- Code: `.github/workflows/ci-retry.yaml`, `docs/releasing.md`.
