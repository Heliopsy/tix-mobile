## ADDED Requirements

### Requirement: Tell a GitHub rate limit from a network failure

When GitHub answers the release check with 429, or 403 with `X-RateLimit-Remaining: 0` or a `Retry-After`, the app
SHALL say that GitHub is limiting update checks from this network and the local time it will try again, from
`Retry-After` or `X-RateLimit-Reset`. Any other unexpected HTTP status SHALL be reported as an error answered by
GitHub with its status, never as GitHub not being reached.

#### Scenario: Quota spent

- **WHEN** GitHub answers 403 with `X-RateLimit-Remaining: 0` and a reset at 14:40 local time
- **THEN** Settings says GitHub is limiting update checks from this network and the app will try again after 14:40

#### Scenario: Server error

- **WHEN** GitHub answers 502
- **THEN** Settings says GitHub answered the update check with an error (HTTP 502)

### Requirement: Spend as little of the shared GitHub quota as possible

The app SHALL send the ETag of the last release answer as `If-None-Match` and reuse the stored release when GitHub
answers 304. After a rate limit it SHALL make no release request, automatic or Check now, until the retry time.

#### Scenario: Nothing new

- **WHEN** the latest release has not changed since the last check
- **THEN** GitHub answers 304 and the app uses the release it kept

#### Scenario: Backing off

- **WHEN** a check was rate limited until 14:40 and Check now is picked at 14:30
- **THEN** no request is made and the rate-limit message shows again
