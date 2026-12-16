# Tasks

- [x] Vendor tix's API with `session.signup` and regenerate the client (draft until tix releases it)
- [x] `AuthRepository.signUp`, wrapping non-field failures as `signUpFailed`
- [x] Connect flow: `signUp` then the normal sign-in; `signedUpNotSignedIn` when that sign-in fails
- [x] Connect screen: Create an account while `sign_up` is offered, field errors under their fields
- [x] `session.signup` in the capability registry
- [x] Strings in en, bg, de and fr
- [x] Tests: repository, flow, screen (hidden, shown, happy path, field errors, uniform failure, network) at
      compact and expanded width
- [x] README feature list
- [ ] Bump `tix.lock` to the tix release with sign-up and run `just openapi-sync gen`
