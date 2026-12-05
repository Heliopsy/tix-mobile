## MODIFIED Requirements

### Requirement: Recovery codes and removal confirm first

Making new recovery codes and removing the second factor SHALL each confirm first, saying what stops working.
Removing a confirmed second factor SHALL ask for its current code or an unused recovery code and send it as the
`code` of `DELETE /auth/totp`.

#### Scenario: Remove

- **WHEN** the person removes their second factor and confirms with their current code
- **THEN** the app sends `DELETE /auth/totp` with that code and offers to set it up again

#### Scenario: Wrong or missing code

- **WHEN** the server refuses the removal as invalid on the `code` field
- **THEN** the refusal is shown under the code field, the sheet stays open and the factor stays

#### Scenario: Unconfirmed enrolment

- **WHEN** an enrolment that was never confirmed is removed
- **THEN** the request carries no code
