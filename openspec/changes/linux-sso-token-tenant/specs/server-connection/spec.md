## ADDED Requirements

### Requirement: A token lands in its own tenant

Connecting with a token SHALL send no `X-Tix-Tenant` header, so tix answers in the token's own tenant, and SHALL take the connection's tenant from that answer. A token in another tenant than the connection it was given to replace SHALL be saved as a new connection, leaving that one as it was.

#### Scenario: A second tenant on a saved server

- **WHEN** a person with a token connection in `default` adds a connection to that instance with a token made in `toc-bizdev`
- **THEN** `whoami` is sent without `X-Tix-Tenant`, and the instance holds a connection in each tenant

#### Scenario: Replacing with another tenant's token

- **WHEN** a person replaces the token of a connection in `default` with a token made in `toc-bizdev`
- **THEN** the `default` connection stays and a `toc-bizdev` connection is added and made active

### Requirement: The token form says how tenants are chosen

The token form SHALL say, in visible text, that a token opens the tenant it was made in, and that another tenant on the same server is added with a token made there.

#### Scenario: Adding a connection to a saved server

- **WHEN** a person opens the token form to add a connection
- **THEN** the form says the token decides the tenant
