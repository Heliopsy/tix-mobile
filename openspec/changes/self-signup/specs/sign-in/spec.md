## ADDED Requirements

### Requirement: Create an account is offered only when the server offers it

The sign-in form SHALL offer Create an account only while the server's sign-in options carry `sign_up` and
password sign-in is allowed. Options without it, a tix without the field, and options that could not be read
SHALL offer nothing.

#### Scenario: Sign-up off

- **WHEN** the server's sign-in options carry no `sign_up`
- **THEN** the sign-in form shows no Create an account

#### Scenario: Sign-up on

- **WHEN** the server's sign-in options carry `sign_up` with role `viewer`
- **THEN** the sign-in form shows Create an account, and its form says new accounts start as viewers

### Requirement: The sign-up form follows the server

The sign-up form SHALL ask for an address, an optional handle and display name, and a password twice, and send
them to `POST /api/v1/auth/signup`. It SHALL refuse to send without an address or password or when the two
passwords differ, and leave every other rule to the server. Accepted domains SHALL be shown when the server lists
them.

#### Scenario: Passwords differ

- **WHEN** the two passwords differ
- **THEN** the form says so under the second one and nothing is sent

#### Scenario: Domains mode

- **WHEN** `sign_up` lists the domain `example.org`
- **THEN** the form says it accepts addresses at example.org

### Requirement: A refusal is shown under its field

A sign-up refused as `invalid` naming `email`, `password`, `handle` or `display_name` SHALL be shown under that
field with the server's message, keeping what was typed. A refusal naming no field the form draws SHALL be shown
below the form, never dropped.

#### Scenario: Short password

- **WHEN** the server refuses the sign-up as invalid naming `password`
- **THEN** its message is shown under the password field and the form stays open

### Requirement: Other sign-up failures read the same

Any other failure of the sign-up request, including a network failure, throttling and `not_found`, SHALL be shown
as the account could not be created, followed by the reason. A `not_found` SHALL read the sign-in options again.

#### Scenario: Network failure

- **WHEN** the sign-up request cannot reach the server
- **THEN** the form says the account could not be created and that the server could not be reached

### Requirement: An accepted sign-up signs in as a sign-in does

When the server accepts a sign-up, the app SHALL sign in with the address from the answer and the password just
typed through the normal password sign-in, following its challenges and tenant choice, and save the session in
secure storage only. When that sign-in fails, the app SHALL return to the sign-in form with the address kept and
say the sign-up was sent but signing in did not work.

#### Scenario: Sign-up then sign-in

- **WHEN** the server accepts a sign-up and then the sign-in with the same address and password
- **THEN** a sign-in connection is saved and its session is in secure storage

#### Scenario: Address already taken

- **WHEN** the server accepts a sign-up but refuses the sign-in that follows
- **THEN** the sign-in form is shown with the address filled in and the reason, and nothing is stored
