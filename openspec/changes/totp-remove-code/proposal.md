# Proposal

## Why

tix 0.71.6 removes a confirmed second factor only on its current code or an unused recovery code, sent as
`{"code": "..."}` in the body of `DELETE /auth/totp`. A missing or wrong code is refused as invalid on the `code`
field and the factor stays. The app's remove confirmation sent no body, so removing the factor always failed
against 0.71.6.

## What Changes

- Removing the second factor opens a sheet that says what stops working and asks for the current code or a
  recovery code, then sends it.
- A refusal naming the `code` field is shown under the field and the sheet stays open with what was typed.
- An enrolment that was never confirmed is still dropped without a code; the repository sends no body when it is
  given none.

## Impact

- Capabilities: `account-security`.
- Code: `data/repositories/security_repository.dart`, `features/security` (provider and screen), l10n (three
  strings added in English, Bulgarian, German and French).
