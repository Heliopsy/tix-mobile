# Tasks

- [x] `ProjectRole` and `ProjectRights`, from `your_role` or the tenant `Access`
- [x] `projectRightsProvider` per project key
- [x] Task detail: editors, menu, commands, composer, attach, checklist and delete follow the rights
- [x] Task list: New task, bulk actions and the view-only line; quick add offers writable projects only
- [x] Project settings and custom fields follow the rights; import needs maintainer; delete needs the tenant-wide right
- [x] Refusals: forbidden names the role, not found shows the no-longer-shared state
- [x] `CacheStore.removeWhere`; dropping a project from cache, lists, stars and offline selection
- [x] Drop on a full project list without it and on not found; `project.access_changed` reloads
- [x] Project access screen: restricted switch, grants, grant sheet, role change, remove
- [x] Fake server serves `your_role`, access and grants
- [x] Strings in en, bg, de, fr
- [x] README feature list
- [x] Tests: rights table, provider fallback, hidden actions per role, refusals, revoked access, access screen
- [x] Vendor tix's API document from its branch, use the generated client, bind the grant operations
- [ ] Pin the tix release with per-project permissions (waits on the tix release)
- [ ] Point the access screen's help at tenancy.md#project-access once the pinned docs have it
