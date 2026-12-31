# ci-recovery

## ADDED Requirements

### Requirement: Platform failures are retried once

When a CI run fails and every failed job, besides the `CI ok` roll-up, either ran no step or failed first in job
set-up, the tool or Flutter download, or the Linux build dependencies step, the CI retry workflow SHALL recover it
once. A job that failed in any other step SHALL never be retried.

#### Scenario: No runner for a pull request build

- **WHEN** a pull request's CI run fails because no hosted macOS runner picked up the iOS build
- **THEN** the failed jobs are rerun once

#### Scenario: Stalled apt mirror

- **WHEN** the Linux build dependencies step hits its 10-minute limit because a package mirror stalled
- **THEN** the failed job is recovered like a runner shortage

#### Scenario: A failing build step

- **WHEN** a CI run fails in the Android build step
- **THEN** nothing is rerun or re-queued

### Requirement: Dropped merge-queue entries are re-queued

When a merge-queue CI run fails only for platform reasons and the queue removed that entry for failed checks, the
workflow SHALL enqueue the pull request again with the release App's token, provided it is open, not a draft, not
queued and has no commits newer than the group, and SHALL comment on the pull request saying why.

#### Scenario: macOS runner shortage in the queue

- **WHEN** the queue drops pull request 214 because its macOS build was never picked up
- **THEN** pull request 214 is back in the queue and carries a comment naming the cancelled job

#### Scenario: Pushed to since

- **WHEN** the pull request was pushed to after it entered the queue
- **THEN** it is not re-queued

### Requirement: Re-queues are bounded

The workflow SHALL re-queue a pull request at most twice per head commit. Past that, or without the release App's
credentials, or when the enqueue is refused, it SHALL comment asking for a re-queue by hand instead.

#### Scenario: Third drop of the same commit

- **WHEN** the queue drops a pull request a third time for platform reasons with the same head commit
- **THEN** it is not re-queued and the comment asks a person to re-queue it

#### Scenario: No App credentials

- **WHEN** `RELEASE_APP_CLIENT_ID` or `RELEASE_APP_PRIVATE_KEY` is not set
- **THEN** the pull request is not re-queued and the comment asks for a re-queue by hand
