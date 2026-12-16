# Tasks

- [ ] Vendor tix's API with `session.signup` and regenerate the client (draft until tix releases it)
- [ ] `AuthRepository.signUp`, wrapping non-field failures as `signUpFailed`
- [ ] Connect flow: `signUp` then the normal sign-in; `signedUpNotSignedIn` when that sign-in fails
- [ ] Connect screen: Create an account while `sign_up` is offered, field errors under their fields
- [ ] `session.signup` in the capability registry
- [ ] Strings in en, bg, de and fr
- [ ] Tests: repository, flow, screen (hidden, shown, happy path, field errors, uniform failure, network) at
      compact and expanded width
- [ ] README feature list
- [ ] Bump `tix.lock` to the tix release with sign-up and run `just openapi-sync gen`
