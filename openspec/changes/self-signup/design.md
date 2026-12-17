# Design

## Discovery

The only signal is `sign_up` in `GET /api/v1/auth/sso/options`, which tix sends only while sign-up is offered on
the tenant the request resolves to and that tenant takes passwords. The app reads it from the options it already
fetches for provider buttons. No version check, no probing the endpoint: an absent field, an older tix and a
failed options request all mean no Create an account.

## Signing in afterwards

tix answers every accepted sign-up the same way, whether the address was free or taken, and mints no session, so
that sign-up cannot tell anyone which addresses exist. The app then calls the ordinary password sign-in with the
same address (as tix normalised it in the receipt) and password. That is the sign-in the person would make by
hand on the next screen; it does not reveal more than a sign-in already does. Every challenge the login answers
(code, enrol, password change) and the tenant choice follow as for any sign-in, and the session goes to secure
storage through the same save.

If that sign-in fails for any reason, the app does not try to explain why (it cannot know whether the address was
already taken). It returns to the sign-in form with the address kept, and shows the server's receipt message
with the sign-in error.

## Errors

The repository leaves an `invalid` refusal that names a field as it is, so the screen can draw it under the
field. Every other failure of the sign-up call is wrapped as `signUpFailed` carrying the original, and is shown
as "Could not create the account." followed by the original's text, network failures and throttling included.
A refusal naming a field the form does not draw is shown below the form with the screen's other errors,
never dropped.

The app checks only what a form needs before sending: an address and a password are present and the two
password fields match. Length, address syntax, handle rules and domains are left to tix.

A `not_found` from sign-up means the server stopped offering it since the options were read; the app reads the
options again, which hides the option.
