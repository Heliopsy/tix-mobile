# Tasks

- [x] The repository sends the code in the body of `DELETE /auth/totp`, and no body without one
- [x] The remove sheet asks for the current code or a recovery code
- [x] A refusal on the `code` field is shown under the field and the sheet stays open
- [x] Strings in English, Bulgarian, German and French
- [x] Tests: the body sent, an unconfirmed enrolment without a code, a missing and a wrong code, then success
