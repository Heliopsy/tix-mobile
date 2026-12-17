## MODIFIED Requirements

### Requirement: An instance holds one or more connections

Each instance SHALL hold at least one connection: a token connection or a sign-in connection. Each connection SHALL record its kind, a label, the handle it acts as and the tenant it targets. Saving a connection of the same kind, handle and tenant on the same instance SHALL replace it rather than add another. A tenant the app could not learn SHALL match no other connection.

#### Scenario: Reconnecting replaces

- **WHEN** a person connects twice to the same address with tokens of the same handle and tenant
- **THEN** one connection remains

#### Scenario: One handle in two tenants

- **WHEN** a person connects to the same address with tokens of the same handle in tenants `default` and `toc-bizdev`
- **THEN** two connections remain, one in each tenant

#### Scenario: Tenants the server does not name

- **WHEN** two tokens of the same handle answer `whoami` without a tenant key the app can learn
- **THEN** two connections remain

#### Scenario: Removing the last connection removes the instance

- **WHEN** a person removes the only connection of an instance
- **THEN** the instance is no longer listed
