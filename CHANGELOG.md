# Changelog

## [0.30.0](https://github.com/Heliopsy/tix-mobile/compare/v0.29.0...v0.30.0) (2026-12-30)


### Features

* **api:** send Accept-Language with the app's language ([#209](https://github.com/Heliopsy/tix-mobile/issues/209)) ([db929da](https://github.com/Heliopsy/tix-mobile/commit/db929da36bb3a14397cbcb7809beb8600c69a2f5))
* **audit:** fold Activity runs on the server and use its localised labels ([#215](https://github.com/Heliopsy/tix-mobile/issues/215)) ([6852f50](https://github.com/Heliopsy/tix-mobile/commit/6852f50ec9275205e8e64d251781c15bbddb0363))
* pin tix v0.80.0 and show access levels, visibility modes and access explanations ([#217](https://github.com/Heliopsy/tix-mobile/issues/217)) ([1d67693](https://github.com/Heliopsy/tix-mobile/commit/1d67693ee419058b25be16ce4929e7eefa9b5a11))
* share Activity's filter pills with Live events and complete status: in quick add ([#208](https://github.com/Heliopsy/tix-mobile/issues/208)) ([e958816](https://github.com/Heliopsy/tix-mobile/commit/e958816636bc1e8733952e4eb21c99b5e34be3fb))


### Dependencies

* **deps:** bump the pub group with 6 updates ([#213](https://github.com/Heliopsy/tix-mobile/issues/213)) ([44661fe](https://github.com/Heliopsy/tix-mobile/commit/44661feea94ad3666c17abc8be9bf2f6c704ea4a))

## [0.29.0](https://github.com/Heliopsy/tix-mobile/compare/v0.28.0...v0.29.0) (2026-12-18)


### Features

* **audit:** rebuild Activity on tix's server-side filter ([#205](https://github.com/Heliopsy/tix-mobile/issues/205)) ([e263363](https://github.com/Heliopsy/tix-mobile/commit/e2633636049db65c13c6dea5d8286ca794bea9f2))
* pin tix v0.78.0 and respect the workflow's create_in states ([#206](https://github.com/Heliopsy/tix-mobile/issues/206)) ([cd6fd71](https://github.com/Heliopsy/tix-mobile/commit/cd6fd715846a9679d4f4d1f4456dcf5a18f7e561))


### Bug Fixes

* **audit:** keep picked days put and make Activity filters readable ([#202](https://github.com/Heliopsy/tix-mobile/issues/202)) ([9d16aef](https://github.com/Heliopsy/tix-mobile/commit/9d16aefce57d31b53321440e588a408012163ced))
* show server-set project and tenant icons, and report GitHub rate limits on the update check ([#203](https://github.com/Heliopsy/tix-mobile/issues/203)) ([9dc28d1](https://github.com/Heliopsy/tix-mobile/commit/9dc28d11d9004d73f6c029c8d0c9505abebd5691))

## [0.28.0](https://github.com/Heliopsy/tix-mobile/compare/v0.27.0...v0.28.0) (2026-12-17)


### Features

* **instances:** rename a saved server and its sign-ins ([#198](https://github.com/Heliopsy/tix-mobile/issues/198)) ([618a1da](https://github.com/Heliopsy/tix-mobile/commit/618a1da9212111258721d61b6997899139fcc7e6))


### Bug Fixes

* **connect:** offer SSO on Linux without a handler and keep tokens in their own tenant ([#199](https://github.com/Heliopsy/tix-mobile/issues/199)) ([7182627](https://github.com/Heliopsy/tix-mobile/commit/71826271d6ae61b5db1a21a531fee95aa151067c))

## [0.27.0](https://github.com/Heliopsy/tix-mobile/compare/v0.26.0...v0.27.0) (2026-12-17)


### Features

* **connect:** create an account where the server offers sign-up ([099ba51](https://github.com/Heliopsy/tix-mobile/commit/099ba510d7e49147576409d5d6f36415c9eb413f))
* **connect:** scan a QR code to connect ([#187](https://github.com/Heliopsy/tix-mobile/issues/187)) ([6144b25](https://github.com/Heliopsy/tix-mobile/commit/6144b257bb94878ba5580de7f40f8025f416e943))
* **design:** avatars draw a picture over the monogram ([72c55d1](https://github.com/Heliopsy/tix-mobile/commit/72c55d1aae85461a66ae6f1d8d65a8d476926ab5))
* **people:** bind actor pictures to tix v0.75.0 ([6460967](https://github.com/Heliopsy/tix-mobile/commit/64609676903e302181cd1be51a94841d65b0fad8))
* **people:** draw and set profile pictures for people and agents ([317c622](https://github.com/Heliopsy/tix-mobile/commit/317c622e9040ba8d87d08e366c9b795d5589b110))
* **projects:** follow per-project permissions and manage project access ([#195](https://github.com/Heliopsy/tix-mobile/issues/195)) ([4e2e50c](https://github.com/Heliopsy/tix-mobile/commit/4e2e50c49f082e82e2c579e64821697c4261c330))


### Dependencies

* list the v0.75.0 operations as pending until their screens land ([f8b2e39](https://github.com/Heliopsy/tix-mobile/commit/f8b2e391b1261094875f6bc1fa3046de52fdc4fc))
* pin tix at v0.75.0 ([755358a](https://github.com/Heliopsy/tix-mobile/commit/755358a4faf7937ad30e28af0c0ee24e48ba6016))

## [0.26.0](https://github.com/Heliopsy/tix-mobile/compare/v0.25.0...v0.26.0) (2026-12-16)


### Features

* **connect:** start a fresh install on this device, filled in ([0c53e5d](https://github.com/Heliopsy/tix-mobile/commit/0c53e5d762eacda58829c6ee55b0682a1ba74995))


### Dependencies

* pin tix at v0.73.0 and go 1.27.5 ([b9ba3e5](https://github.com/Heliopsy/tix-mobile/commit/b9ba3e5537cdee3773f51b7c61a93f98328c76ab))

## [0.25.0](https://github.com/Heliopsy/tix-mobile/compare/v0.24.0...v0.25.0) (2026-12-05)


### Features

* **account:** say when a calendar feed ends with its token ([50296ed](https://github.com/Heliopsy/tix-mobile/commit/50296edc2ec91926112834ed17fdbb4b290592d5))
* **tasks:** bind the dependency graph operation to the task screen ([6e08a4f](https://github.com/Heliopsy/tix-mobile/commit/6e08a4fa30830c587491f56b91574d842a970aee))
* **tasks:** show dependencies the way tix 0.71 reports them ([73afd69](https://github.com/Heliopsy/tix-mobile/commit/73afd6975c616a2bf48edb67a8fba5d7c76dbe27))


### Bug Fixes

* **security:** ask for the current code to remove the second factor ([822f3dc](https://github.com/Heliopsy/tix-mobile/commit/822f3dcfaa8cb4f69fb4292fe54ad953f2319c86))
* **tokens:** offer the sso:admin and scim:provision scopes tix 0.71 lists ([b85772f](https://github.com/Heliopsy/tix-mobile/commit/b85772f49f2eeec85d59e28195ec02b9203ef5d9))


### Dependencies

* **android:** agp 9.3.1, kotlin 2.4.20 and gradle 9.5.0 for flutter 3.50 ([e632c94](https://github.com/Heliopsy/tix-mobile/commit/e632c94e95f90aae1c9d7c207d6303e38ad1abc0))
* **deps:** bump addressable from 2.9.2 to 2.10.0 ([39f80ef](https://github.com/Heliopsy/tix-mobile/commit/39f80ef55a51f47656358122b93c155373de7ae8))
* **deps:** bump go_router, material_ui and very_good_analysis ([d80d189](https://github.com/Heliopsy/tix-mobile/commit/d80d189d9c47d64cda51b9fbfe60784b2e516a13))
* flutter 3.50.1 and dart 3.14 ([213317b](https://github.com/Heliopsy/tix-mobile/commit/213317b3fc541e56b86b007e0c2f7716fc892ad0))
* pin tix at v0.71.5 ([a510f02](https://github.com/Heliopsy/tix-mobile/commit/a510f02dff21ad465a4c13d133142db9814afb64))
* pin tix at v0.71.6 ([dba5ea1](https://github.com/Heliopsy/tix-mobile/commit/dba5ea1417bbc47e997346cc18f53ac8582d56b0))
* regenerate the sign-in options provider hash ([ead724f](https://github.com/Heliopsy/tix-mobile/commit/ead724fa58673e8b47bb7caf126bc47eec51ba3a))

## [0.24.0](https://github.com/Heliopsy/tix-mobile/compare/v0.23.2...v0.24.0) (2026-11-25)


### Features

* **dav:** hand a CalDAV account to Reminders, DAVx5 or the clipboard ([7a4d714](https://github.com/Heliopsy/tix-mobile/commit/7a4d71489aea3488e170cc0433800de0634b2e12))
* **dav:** read CalDAV setup and app passwords from tix ([918dbca](https://github.com/Heliopsy/tix-mobile/commit/918dbcabb0bd6f06ea22d6bde22f513a74307257))
* **dav:** set up tasks in other apps from Settings ([add4512](https://github.com/Heliopsy/tix-mobile/commit/add451253f9709e417150f5bbc91aac70aab76dd))

## [0.23.2](https://github.com/Heliopsy/tix-mobile/compare/v0.23.1...v0.23.2) (2026-11-24)


### Bug Fixes

* **session:** see refusals the widgets' background run records while the app is open ([4776efc](https://github.com/Heliopsy/tix-mobile/commit/4776efc06b3026ca1664008e1fe3fc473078386c))
* **sign-in:** keep provider sign-ins through restarts, stale tabs and server refusals ([f515857](https://github.com/Heliopsy/tix-mobile/commit/f51585714b5742bbecb8dd9e8848066b37b37291))
* **sign-in:** say when a provider sign-in was declined or refused ([26b608e](https://github.com/Heliopsy/tix-mobile/commit/26b608e1ceee4c29a9592e0798c3c81f7b172ad4))

## [0.23.1](https://github.com/Heliopsy/tix-mobile/compare/v0.23.0...v0.23.1) (2026-11-23)


### Dependencies

* **deps:** bump fastlane from 2.241.2 to 2.242.0 in the bundler group ([a2a6848](https://github.com/Heliopsy/tix-mobile/commit/a2a6848b0e12315dc88a6f4b7c7763d856fa299b))
* **deps:** bump the pub group across 1 directory with 4 updates ([f1c4a7d](https://github.com/Heliopsy/tix-mobile/commit/f1c4a7d168c7be270027f12b2342e2681c645825))

## [0.23.0](https://github.com/Heliopsy/tix-mobile/compare/v0.22.1...v0.23.0) (2026-11-20)


### Features

* **sign-in:** sign in with the tenant's identity providers ([2b61b6e](https://github.com/Heliopsy/tix-mobile/commit/2b61b6efb4bc35e4331de2bec62c0cc610f7ff22))

## [0.22.1](https://github.com/Heliopsy/tix-mobile/compare/v0.22.0...v0.22.1) (2026-11-19)


### Bug Fixes

* **session:** sign out and stop syncing when the server refuses the session ([e06d6da](https://github.com/Heliopsy/tix-mobile/commit/e06d6da68279fd88530dcf998e618ba1addf6f87))
* **session:** stop syncing on a refused token and in the widgets' background run ([02c1488](https://github.com/Heliopsy/tix-mobile/commit/02c1488f09aca7c58d972da279803310514d7b44))
* **settings:** mark refused connections in the instances list and switcher ([bc39468](https://github.com/Heliopsy/tix-mobile/commit/bc394680e0f0cc5b7f233bb6570b24d788dc2afb))

## [0.22.0](https://github.com/Heliopsy/tix-mobile/compare/v0.21.0...v0.22.0) (2026-11-19)


### Features

* **android:** separate Google Play build that updates through Play ([0b7153a](https://github.com/Heliopsy/tix-mobile/commit/0b7153afe1c7489f2c8d5519bc6bc9d575b588a3))

## [0.21.0](https://github.com/Heliopsy/tix-mobile/compare/v0.20.1...v0.21.0) (2026-11-19)


### Features

* **update:** notify new versions, check every three hours and ask the App Store ([c613b61](https://github.com/Heliopsy/tix-mobile/commit/c613b612d503c3f2e4a6b06fa0386aedb607c24d))


### Bug Fixes

* **ci:** give App Review the version's What's New when promoting ([cb30dba](https://github.com/Heliopsy/tix-mobile/commit/cb30dba013891d2605f420962cec069e8a51738b))


### Dependencies

* **fdroid:** fix the recipe for fdroiddata's build server ([3d75812](https://github.com/Heliopsy/tix-mobile/commit/3d758128a2b9da4f7e14738329ec9b21100b63c9))
* **fdroid:** point the recipe at v0.20.1 and build Go from fdroiddata's srclib ([c495458](https://github.com/Heliopsy/tix-mobile/commit/c49545847aa485f69547ef1f3569126922128c93))

## [0.20.1](https://github.com/Heliopsy/tix-mobile/compare/v0.20.0...v0.20.1) (2026-11-15)


### Bug Fixes

* **ios:** start the headless widget engine before setting its channel handler ([570d166](https://github.com/Heliopsy/tix-mobile/commit/570d166f17caf85568d918e6660c91f911d548d9))

## [0.20.0](https://github.com/Heliopsy/tix-mobile/compare/v0.19.0...v0.20.0) (2026-11-15)


### Features

* **ios:** Control Center controls and Siri shortcuts for quick add and the inbox ([3f971b3](https://github.com/Heliopsy/tix-mobile/commit/3f971b31d110a2f9951403fbf8b5fb5470c6774a))


### Bug Fixes

* **ios:** ship the Siri phrases as .strings, which an iOS 15 app target accepts ([46726ea](https://github.com/Heliopsy/tix-mobile/commit/46726ead5314e1cbee93a1e399e34e686a6cebee))

## [0.19.0](https://github.com/Heliopsy/tix-mobile/compare/v0.18.0...v0.19.0) (2026-11-15)


### Features

* **tasks:** drag saved filters into order and say which view they keep ([7cddf99](https://github.com/Heliopsy/tix-mobile/commit/7cddf99ff9b40aa626f00413ec8470c2e3c8b665))
* **tasks:** format descriptions with the web's Markdown toolbar ([ee8b20c](https://github.com/Heliopsy/tix-mobile/commit/ee8b20c54d813174adaabcb7e286052c9b57e769))

## [0.18.0](https://github.com/Heliopsy/tix-mobile/compare/v0.17.0...v0.18.0) (2026-11-14)


### Features

* **tenants:** read tenant icons through the generated client ([9022469](https://github.com/Heliopsy/tix-mobile/commit/9022469e273afa2901fce8fb0832ced4d39f66b3))
* **tenants:** show tenant icons in the switcher and set them in tenant settings ([7c49886](https://github.com/Heliopsy/tix-mobile/commit/7c498863f3733230c67ec2743ad8e7d56ee1760b))


### Dependencies

* pin tix at v0.61.0 ([42d5379](https://github.com/Heliopsy/tix-mobile/commit/42d5379d834392f2949185236a4862513be8da0b))

## [0.17.0](https://github.com/Heliopsy/tix-mobile/compare/v0.16.0...v0.17.0) (2026-11-14)


### Features

* **release:** read the release check through the generated client ([a6e5dfe](https://github.com/Heliopsy/tix-mobile/commit/a6e5dfe07febfe77a7b4c0516feef4d96831f841))
* **release:** show the server's version, its upgrade commands and release notes ([1479425](https://github.com/Heliopsy/tix-mobile/commit/1479425756f92e95d541177e90ea388274b4931d))


### Bug Fixes

* **ios:** declare standard encryption so TestFlight builds are installable ([48d77fd](https://github.com/Heliopsy/tix-mobile/commit/48d77fd208dc84dee7fe2d35e791ab393a6c16ff))

## [0.16.0](https://github.com/Heliopsy/tix-mobile/compare/v0.15.0...v0.16.0) (2026-11-13)


### Features

* a (?) on every screen that opens its section of the tix docs ([d8ff6b5](https://github.com/Heliopsy/tix-mobile/commit/d8ff6b5e246a4904b2fb04559362c90da725dee0))
* **admin:** tenant session and artifact limits ([e23dab5](https://github.com/Heliopsy/tix-mobile/commit/e23dab5742c44bb0de9cf1493729ce6c48538d27))
* **connect:** choose a new password and set up a second factor at sign-in ([7a9a70b](https://github.com/Heliopsy/tix-mobile/commit/7a9a70b275cbe678dc3dff3548c7363ee7a05e2a))
* **connect:** explain each field with an (i), and tidy server addresses ([378fbff](https://github.com/Heliopsy/tix-mobile/commit/378fbfffb98e7a49a0bd18715917ea454c755ca3))
* **connect:** stay signed in ([4397e85](https://github.com/Heliopsy/tix-mobile/commit/4397e85fd17396bf61fa22fb9f88ae418bb58bdf))
* **keyboard:** share one key table with tix web ([73a0763](https://github.com/Heliopsy/tix-mobile/commit/73a076325b200a00865250d1edd3a12ca7f1cdea))
* name things as tix web does and follow its nav order ([91029b9](https://github.com/Heliopsy/tix-mobile/commit/91029b96b3685834c31adfeeb99af1f4cc6ae987))
* **quick:** add with details, a form with a field per attribute ([1e5a6c9](https://github.com/Heliopsy/tix-mobile/commit/1e5a6c9bf93f796377f52833c5aadb33b5e819a8))
* statistics, actor pages and connect an agent, as on the web ([24a8f8e](https://github.com/Heliopsy/tix-mobile/commit/24a8f8ebe05f537a08f2696702db66b8b0d6f28f))
* **tasks:** a summary line under the filter, as the web's task heading ([72f9d9d](https://github.com/Heliopsy/tix-mobile/commit/72f9d9de10f6f092fb59723d15b028eb6b90ac56))
* **tasks:** claim, waiting, repeat and checklist marks on rows and cards ([ad11e52](https://github.com/Heliopsy/tix-mobile/commit/ad11e52be97b029b06fdd751d3f20a4a46546f87))
* **tasks:** count the whole selection from tix's tally ([0c1477d](https://github.com/Heliopsy/tix-mobile/commit/0c1477d28fe9f58003cfd6a49f7fc852d77f9861))
* **tasks:** draw the whole subtask tree with folding ([82ad9fe](https://github.com/Heliopsy/tix-mobile/commit/82ad9fe50046efbb411603399f0f35a67a11dc0b))
* **tasks:** group lanes by assignee, priority, tag or due ([5abb00a](https://github.com/Heliopsy/tix-mobile/commit/5abb00ab5bb2525bdd00ce852cd65a4f92beabbf))
* **tasks:** hold rows that arrive above the reader behind an "N new, show" pill ([97089dc](https://github.com/Heliopsy/tix-mobile/commit/97089dcec894d0c46fdc2273d4a2ce48e695a405))
* **tasks:** include the tasks I hold in My work, and badge its overdue count ([34a645c](https://github.com/Heliopsy/tix-mobile/commit/34a645c3c8e5d73e126b86ec6772dc4880359691))
* **tasks:** share a task, and Raw and Copy JSON on history rows ([f82f218](https://github.com/Heliopsy/tix-mobile/commit/f82f21871bd7aa9d641a7d1ecfd51ce84b2de77c))
* **tasks:** suggest filter keys and values as you type, with pickers and a chip per term ([fac9faa](https://github.com/Heliopsy/tix-mobile/commit/fac9faae54149c395018c02b5e161f038124a840))
* **tasks:** tick along the workflow's routes, and Pick a date in row snooze ([6226b5e](https://github.com/Heliopsy/tix-mobile/commit/6226b5e3bdbd980b1e988ea657fbfd19a1a6f778))
* **tokens:** rotate any active token with a grace window, and mark retiring ones ([a11e90e](https://github.com/Heliopsy/tix-mobile/commit/a11e90ead8b8936dbb348b7c2cc39f169afab8e6))
* **transfer:** import in five steps with column and value mapping ([7e0045e](https://github.com/Heliopsy/tix-mobile/commit/7e0045ee5c02f65fafa337f2ea23429c39f450f9))


### Bug Fixes

* **help:** a docs section for Statistics, actor pages, Connect an agent, Live events and project import ([974a5ae](https://github.com/Heliopsy/tix-mobile/commit/974a5ae1035def48f77b15c62838fd29f5c52ca0))
* **help:** the import wizard opens the web's import section ([b844918](https://github.com/Heliopsy/tix-mobile/commit/b844918d11a8e950a544a60c574f0b656316ed2e))
* **l10n:** count claims in Bulgarian with a plural, like the other languages ([94fca76](https://github.com/Heliopsy/tix-mobile/commit/94fca761ebe836d599615c9c99cfe92ba314e601))
* **l10n:** make the new-rows pill a plural in every language, so Bulgarian and French can agree ([bd2406b](https://github.com/Heliopsy/tix-mobile/commit/bd2406b553e5f3947343e5a0d3d8d49c7c04f8df))


### Dependencies

* pin tix at v0.58.0 ([b17978f](https://github.com/Heliopsy/tix-mobile/commit/b17978feadc0df6b3ccebe33ee9cc6d3615c92ec))
* pin tix at v0.60.0 ([95a3838](https://github.com/Heliopsy/tix-mobile/commit/95a38389aea672a27f4f768315d7441d8885d090))
* read the doc anchors from tix v0.58.0, which main now pins ([b891ecf](https://github.com/Heliopsy/tix-mobile/commit/b891ecf8851f6e5828bd02d7157fa13414674a18))
* read the doc anchors from tix v0.60.0 ([821f185](https://github.com/Heliopsy/tix-mobile/commit/821f18542ce6f09d0080ff23d51f43af96cb7bcb))
* regenerate the filter suggestions provider ([1310335](https://github.com/Heliopsy/tix-mobile/commit/131033593b08bfb78aea5c23543b322ab808758d))
* regenerate the listing provider ([e7fabc2](https://github.com/Heliopsy/tix-mobile/commit/e7fabc2f484a37cd5f8fb987bb872c40fb9b2703))
* regenerate the quick add providers ([cc63cbd](https://github.com/Heliopsy/tix-mobile/commit/cc63cbd1b61e59071b345497aa4535f177022134))
* regenerate the router ([20cba4b](https://github.com/Heliopsy/tix-mobile/commit/20cba4bcdd36ef916b4e681321a44439c1fc3d30))
* regenerate the tasks screen provider ([e29493b](https://github.com/Heliopsy/tix-mobile/commit/e29493bb12c2348f34577e14d2d07557460ef8dc))

## [0.15.0](https://github.com/Heliopsy/tix-mobile/compare/v0.14.0...v0.15.0) (2026-11-12)


### Features

* **tasks:** move a task to another project ([c617aab](https://github.com/Heliopsy/tix-mobile/commit/c617aab28f5fe57adbbcf5f500678a65d6c7f684))
* **tasks:** show the token behind a change and react to comments ([20f61a6](https://github.com/Heliopsy/tix-mobile/commit/20f61a6f2dcae37ff427bf95aac40352cd4c8621))


### Bug Fixes

* **tasks:** keep reactions on after a deleted comment's 404, and toggle at once ([a1b73d4](https://github.com/Heliopsy/tix-mobile/commit/a1b73d48053c540f59c5b9fba619665b2a380c73))


### Dependencies

* go 1.27.4, which the pinned tix requires ([13f3a80](https://github.com/Heliopsy/tix-mobile/commit/13f3a801abf3f280dd0e4f8ed012ac1ac38b30e4))
* pin tix at the merged comment reactions commit ([050ca33](https://github.com/Heliopsy/tix-mobile/commit/050ca3330e51e4e38fec8e02409dd9c041773070))
* pin tix at v0.57.0 ([a2fe484](https://github.com/Heliopsy/tix-mobile/commit/a2fe484515fd24539ba40e4f12eadbaae80047b0))

## [0.14.0](https://github.com/Heliopsy/tix-mobile/compare/v0.13.2...v0.14.0) (2026-11-11)


### Features

* **audit:** copy an audit entry or a Watch event as the JSON tix sent ([08a145e](https://github.com/Heliopsy/tix-mobile/commit/08a145eeaf34907a37f07959687dcbe2aff97d52))
* **shell:** call Watch Activity, as the web does ([dde076b](https://github.com/Heliopsy/tix-mobile/commit/dde076bb0b17ff281e5844561700fefead0f2510))
* **tasks:** hand a task to a coding agent, as the web does ([366a66f](https://github.com/Heliopsy/tix-mobile/commit/366a66f36e609e3a3fa255734b93163869fc3a49))
* **tasks:** name the API token a change was made with in history and Watch ([894bd0a](https://github.com/Heliopsy/tix-mobile/commit/894bd0a3dc15811177571213e787760d79bc0b5c))
* **tasks:** say how many tasks an agent holds, as the web does ([bb4cc33](https://github.com/Heliopsy/tix-mobile/commit/bb4cc337510d32ba5a74501dce05e83fdf16c159))


### Bug Fixes

* **design:** draw the blocked state in red, as tix does everywhere else ([0c6ebbb](https://github.com/Heliopsy/tix-mobile/commit/0c6ebbb8f4026a1f02751107d74c1c480d784bca))
* **l10n:** keep the French held-by-agent string free of plurals like the template ([9be5ddd](https://github.com/Heliopsy/tix-mobile/commit/9be5ddddcaf8ea4228f78f5c3f65263815ebd090))
* **tasks:** stop rows and cards staying highlighted after they were opened ([2589114](https://github.com/Heliopsy/tix-mobile/commit/258911493aaefbd808527aab88508674115e7890))

## [0.13.2](https://github.com/Heliopsy/tix-mobile/compare/v0.13.1...v0.13.2) (2026-11-11)


### Bug Fixes

* **quick:** open quick add on the project on show ([88e2206](https://github.com/Heliopsy/tix-mobile/commit/88e22064fec4a96db6756f137cb154cc93b649a3))

## [0.13.1](https://github.com/Heliopsy/tix-mobile/compare/v0.13.0...v0.13.1) (2026-11-11)


### Bug Fixes

* **shell:** make Watch a normal destination instead of a bare icon ([87275db](https://github.com/Heliopsy/tix-mobile/commit/87275dbd737ca284e9c8e152212bd03e5fe56976))
* **tasks:** let the list take the whole window until a task opens ([266163f](https://github.com/Heliopsy/tix-mobile/commit/266163fe42687c8f8ca9f38b4d96050a9c68c18a))

## [0.13.0](https://github.com/Heliopsy/tix-mobile/compare/v0.12.0...v0.13.0) (2026-11-10)


### Features

* **design:** swipe toasts away to the left or right as well as down ([4f00fe0](https://github.com/Heliopsy/tix-mobile/commit/4f00fe09aa9e5ca2a29eebb57deee9f07700d8e1))
* **desktop:** show connection, sync and inbox status when hovering the tray icon ([84fcffb](https://github.com/Heliopsy/tix-mobile/commit/84fcffb6046c1992256b1226453016234ee5c43e))
* **keyboard:** keymap presets and keyboard-only navigation ([a5ba000](https://github.com/Heliopsy/tix-mobile/commit/a5ba0000e603cf21fccfd6342a6fc20f99ffda12))
* **shell:** resizable, collapsible rail and a closable task panel on wide windows ([aac1558](https://github.com/Heliopsy/tix-mobile/commit/aac155812c6b4ad86ff366fad22b0be01c782d5e))
* **tasks:** edit a task from its row and animate the tick ([5c325ee](https://github.com/Heliopsy/tix-mobile/commit/5c325eeac01a240295125fef0e632eca07f49ee0))
* **watch:** shortcuts, a live dot that moves, and rows that say who and what ([6ae2d3c](https://github.com/Heliopsy/tix-mobile/commit/6ae2d3cd8f3b41a95b539949744a122c45f205c9))


### Bug Fixes

* **desktop:** let letters typed into a field reach it ([2dfafb9](https://github.com/Heliopsy/tix-mobile/commit/2dfafb94bd82172cae8f91ba5d0fa0b4b5da1659))
* **linux:** bundle libayatana-appindicator 0.6.1 for the tray tooltip ([b65cd3a](https://github.com/Heliopsy/tix-mobile/commit/b65cd3af389800284ca09b2b18eaa69194f584b2))
* **linux:** ship the tray libraries in the tarball ([96a3130](https://github.com/Heliopsy/tix-mobile/commit/96a3130a3346591317a931b58789b4e375262b77))
* **tasks:** put the panel's close button in the task header ([e71f63f](https://github.com/Heliopsy/tix-mobile/commit/e71f63f51c75476f5e8c712e7315af6b54f0be84))

## [0.12.0](https://github.com/Heliopsy/tix-mobile/compare/v0.11.1...v0.12.0) (2026-11-10)


### Features

* **desktop:** check GitHub for updates and install them on restart ([8d12ac0](https://github.com/Heliopsy/tix-mobile/commit/8d12ac05a2522e2f5ee38d0af54ff9749be082b8))
* **desktop:** install updates checksum-only until a signing key is pinned ([4eea6ee](https://github.com/Heliopsy/tix-mobile/commit/4eea6eed3d906b5c2dee38182047cf7d8ffb464e))

## [0.11.1](https://github.com/Heliopsy/tix-mobile/compare/v0.11.0...v0.11.1) (2026-11-10)


### Features

* **watch:** follow the tenant's events live on a Watch screen ([a13569f](https://github.com/Heliopsy/tix-mobile/commit/a13569fdc812a34dd8f31592b8f42e907341b12a))


### Bug Fixes

* **shell:** open the context switcher as a dialog on wide screens ([262d808](https://github.com/Heliopsy/tix-mobile/commit/262d80834ccf6e6a8824d19c235e25583bc6b8de))


### Tests

* **events:** use a known task type in the poll test ([fd01404](https://github.com/Heliopsy/tix-mobile/commit/fd01404d29a6ac219e1e9e17ef29d8965c95a736))
* **watch:** match the unsubscribe frame by value; poll test fits the filtering fake ([27421f9](https://github.com/Heliopsy/tix-mobile/commit/27421f9f48ad8a1c83c9b8a52ddb94c306af60cb))

## [0.11.0](https://github.com/Heliopsy/tix-mobile/compare/v0.10.0...v0.11.0) (2026-11-10)


### Features

* **desktop:** tray icon, close to tray, start at login and one instance ([afa80d3](https://github.com/Heliopsy/tix-mobile/commit/afa80d3b7e99ec07a54338b88ead6b49cb88f225))


### Bug Fixes

* **desktop:** a login launch while tix runs leaves the window alone ([de7b769](https://github.com/Heliopsy/tix-mobile/commit/de7b76925c6fdad75c2713bab749d44e8ac1abe4))

## [0.10.0](https://github.com/Heliopsy/tix-mobile/compare/v0.9.0...v0.10.0) (2026-11-09)


### Features

* an explicit select mode for the list, board and lanes ([d603db2](https://github.com/Heliopsy/tix-mobile/commit/d603db2dde5ad288a55863875ec983245f49a698))
* offer the task:approve scope on new tokens ([21b24d1](https://github.com/Heliopsy/tix-mobile/commit/21b24d1aa1f5f9a435d4a657d6bf233caed0fef9))
* quick settings tiles, notification actions and pinned shortcuts on Android ([7d21d2c](https://github.com/Heliopsy/tix-mobile/commit/7d21d2cd74f9c40ecb63cb55b50760cbbdf42c8b))
* star projects and list them first ([0cbfec2](https://github.com/Heliopsy/tix-mobile/commit/0cbfec2312208f3d439e53e7904404f571285b79))


### Bug Fixes

* hand the outbox from the background engine to the app before it loads ([6367c18](https://github.com/Heliopsy/tix-mobile/commit/6367c1837024a89c812f78f13db682ed283fd2b1))
* leave sign-out out of the context move, init the test binding ([c50c537](https://github.com/Heliopsy/tix-mobile/commit/c50c5379046a4e79b0e3c6c4d47ad76d53e201cc))
* start a switched context fresh instead of refetching the old screen ([7e29a2a](https://github.com/Heliopsy/tix-mobile/commit/7e29a2adfe0459caa017ff6104f2ac29e7f8684d))
* wait for pin support before opening a saved filter's menu, snooze in UTC ([b8bacd8](https://github.com/Heliopsy/tix-mobile/commit/b8bacd8e95fca2354b6b8a37a2d45eb6e64ab52f))
* wait for the old shell to leave the tree before switching ([01249e9](https://github.com/Heliopsy/tix-mobile/commit/01249e99b3a1cb4342e6b242086f1f202e830304))
* watch pin support for every saved filter, not just shared ones ([921c397](https://github.com/Heliopsy/tix-mobile/commit/921c397018cfb39fc00a303989aa2fb08a00368e))


### Dependencies

* pin tix at the merged project stars commit ([05be264](https://github.com/Heliopsy/tix-mobile/commit/05be26421a652ffb25214af0087f1f99c0857f5f))
* pin tix at v0.53.0 ([cb66011](https://github.com/Heliopsy/tix-mobile/commit/cb66011003a7ca56588e3c0c6315c701d30ae917))

## [0.9.0](https://github.com/Heliopsy/tix-mobile/compare/v0.8.0...v0.9.0) (2026-11-09)


### Features

* control the app over adb with dumpsys, tix:// links and shell-only commands ([384abca](https://github.com/Heliopsy/tix-mobile/commit/384abca0c0bbcd8b865360df91515f6af60bb894))


### Bug Fixes

* **adb:** keep section headings clear of the credential redaction ([7c2e9db](https://github.com/Heliopsy/tix-mobile/commit/7c2e9dbadc53598a19d581959122281c0f0aa10f))


### Dependencies

* refresh the router's generated hash ([ea2b08a](https://github.com/Heliopsy/tix-mobile/commit/ea2b08a176e99d6efc515de5155b82344914d272))

## [0.8.0](https://github.com/Heliopsy/tix-mobile/compare/v0.7.0...v0.8.0) (2026-11-09)


### Features

* show why live updates are offline, with connection details you can copy ([3186546](https://github.com/Heliopsy/tix-mobile/commit/3186546c11d254f66d89a8f33ca7e96f1c1a0d8b))

## [0.7.0](https://github.com/Heliopsy/tix-mobile/compare/v0.6.0...v0.7.0) (2026-11-09)


### Features

* purge trashed tasks, manage active sessions, and test webhooks ([1977009](https://github.com/Heliopsy/tix-mobile/commit/19770093025e1d1bf9a31c2ae92ffabb1dbae019))


### Bug Fixes

* **inbox:** keep summary tiles the same size whatever the count ([9527b9e](https://github.com/Heliopsy/tix-mobile/commit/9527b9ec707f65a145a7d9ea0efdf18e9d9e0991))
* **local:** let the engine sleep while live updates poll ([37951a6](https://github.com/Heliopsy/tix-mobile/commit/37951a6bad807f44117ed9fd18e477f9fb4dcc50))
* **maintenance:** read the kept trash page with stored, not peek ([fdd1fca](https://github.com/Heliopsy/tix-mobile/commit/fdd1fca6afe6e4fc4f08abab0495a7a198644e93))
* **shell:** list About under More, and at the foot of the rail ([53d5b0b](https://github.com/Heliopsy/tix-mobile/commit/53d5b0b81d3d92a57faa4da57ad39e10325f2659))
* **shell:** start the live status where the context name ends ([ec3a930](https://github.com/Heliopsy/tix-mobile/commit/ec3a930670e4eea80a9ac11eb353fea3e0a1bb3f))
* show project icons and colours in the project switcher ([a722e24](https://github.com/Heliopsy/tix-mobile/commit/a722e246b1236759c5a537d8ab17bee0c3541e75))

## [0.6.0](https://github.com/Heliopsy/tix-mobile/compare/v0.5.0...v0.6.0) (2026-11-09)


### Features

* accept invites, show leases, date settings, status, bundles and private notifications ([2fc9c94](https://github.com/Heliopsy/tix-mobile/commit/2fc9c948386ae4508f617c133f79676c076ffd86))
* archived projects, manage entries for status and bundles, readable lease lengths ([90f419a](https://github.com/Heliopsy/tix-mobile/commit/90f419a5e8ec0d54fc6096771213ef7c6f80f0eb))
* keep chosen projects available offline ([eeeaad5](https://github.com/Heliopsy/tix-mobile/commit/eeeaad55bc4582e76fa2f71d8352e7d606edccd1))
* link account, security, tokens, calendar and tenant settings from their Settings groups ([2342fe0](https://github.com/Heliopsy/tix-mobile/commit/2342fe0892b988ebee261f8f9c31f963e700dec0))
* queue changes made offline and sync them, asking about conflicts ([23ce41f](https://github.com/Heliopsy/tix-mobile/commit/23ce41f3a588e2feb23678de332974c641f8792e))
* rotate a token connection's API token from the instances screen ([bed725d](https://github.com/Heliopsy/tix-mobile/commit/bed725dea6ee6eb387a12a21d3640a0632e15e55))
* settings grouped by device, account and tenant, with dates that follow your tix preference ([1bcb192](https://github.com/Heliopsy/tix-mobile/commit/1bcb19213ba83c9c6390c42b9e41db9f03cc7d42))


### Bug Fixes

* date settings say why they're missing, and resets reach open views ([70c7f83](https://github.com/Heliopsy/tix-mobile/commit/70c7f83720fd61602c799d9131d06fd3f2867f74))
* keep rotated tokens, name the invite host, and reread the lease ([9390ef9](https://github.com/Heliopsy/tix-mobile/commit/9390ef98b5dd15d78343d5c295c958b8c6e475b6))
* **offline:** stop the prefetch before forgetting a connection ([f15190c](https://github.com/Heliopsy/tix-mobile/commit/f15190c21341527bf911d027e6dee3219309b87e))
* read bundles as bytes so an NDJSON bundle survives its +json type ([df488cc](https://github.com/Heliopsy/tix-mobile/commit/df488cc4331578c0e69a2fb80fe70c69ccf21492))
* **sync:** give the offline sync strings their own keys ([4d40519](https://github.com/Heliopsy/tix-mobile/commit/4d40519fe29f7891ad6ea0a6aa50d227d69d174c))
* **sync:** one outbox per context, and stricter lookups before a resend ([9d36d39](https://github.com/Heliopsy/tix-mobile/commit/9d36d39299af61be670d64615bd1f950145ce3af))
* **sync:** one replay per context, day-old keys, kept outbox, and a warning on sign-out ([0a0958c](https://github.com/Heliopsy/tix-mobile/commit/0a0958c5b424bba88bd44f32b9b9e9b92931d2c6))
* **webhooks:** read the endpoint from the new webhook.put answer ([8cee23b](https://github.com/Heliopsy/tix-mobile/commit/8cee23b806293d6bc1bcc9096c24239c22d5ee28))


### Dependencies

* pin tix with Idempotency-Key and generate header parameters ([80bfd21](https://github.com/Heliopsy/tix-mobile/commit/80bfd21d264cacd798b5cdfae20c56997db07b67))

## [0.5.0](https://github.com/Heliopsy/tix-mobile/compare/v0.4.0...v0.5.0) (2026-11-09)


### Features

* **api:** a bytes twin for operations that answer in a format the request picks ([2682418](https://github.com/Heliopsy/tix-mobile/commit/268241876526802b0919bb17ca5c17849261ecdb))
* **design:** a panel for values tix shows only once ([a1ac52e](https://github.com/Heliopsy/tix-mobile/commit/a1ac52ecab3ef9a6c074f77d227ac9cad9d76cf9))
* fall back to HTTP polling when the event WebSocket keeps failing ([e26f35c](https://github.com/Heliopsy/tix-mobile/commit/e26f35c005c37cdef4ba42ebde0712d03fc9db36))
* Glance home screen widgets on Android ([fb7ff58](https://github.com/Heliopsy/tix-mobile/commit/fb7ff58bdc4f744355770f1fae12d65b49ba517d))
* home screen widgets on iOS and macOS ([db5787f](https://github.com/Heliopsy/tix-mobile/commit/db5787f5216a6a80ab701ecf922fb27274143662))
* home widget snapshots, sync, queue and taps on the Dart side ([c63adfd](https://github.com/Heliopsy/tix-mobile/commit/c63adfd138e2f1530b1d8ba5698d58004c762526))
* keep Inbox's unread badge in sight with six destinations ([e90247d](https://github.com/Heliopsy/tix-mobile/commit/e90247d6adf1112414da077e16d9432282f08fea))
* list the tenant and server screens under Manage ([931aa3f](https://github.com/Heliopsy/tix-mobile/commit/931aa3f6fe478bd3594fa18a1de963f099e75881))
* list users, tokens and transfer in the Manage hub ([4c2c162](https://github.com/Heliopsy/tix-mobile/commit/4c2c1626994a1a4108366fb2f4c3e5d7b001cf1e))
* manage projects, workflows and custom fields from a Manage hub ([7d0e441](https://github.com/Heliopsy/tix-mobile/commit/7d0e441ab3e3ff60911053a356f1855cda73389c))
* poll events through the generated event.poll ([8e43223](https://github.com/Heliopsy/tix-mobile/commit/8e43223b73d5a49edcf8178250a2a0a6648fa19f))
* rest idle local engines and open databases in place ([107b1a6](https://github.com/Heliopsy/tix-mobile/commit/107b1a6c0b826a6d95cb6c56a2dfb02b0392ae64))
* show whether live updates are live, polling or refreshing ([54126f0](https://github.com/Heliopsy/tix-mobile/commit/54126f024f07227e6f3660897bf309fd945c5250))
* tenant and server administration, and your own second factor and SSH keys ([bcb2656](https://github.com/Heliopsy/tix-mobile/commit/bcb265670958ec8c629dd4c78392e8b88c4b75b8))
* users, invites, API tokens, account, calendar feed and export in the app ([c170cf9](https://github.com/Heliopsy/tix-mobile/commit/c170cf94e9ec3535940d3992e0755c4334bfcaa1))
* webhooks, external sync, retention, housekeeping, trash and the audit log ([2875a6d](https://github.com/Heliopsy/tix-mobile/commit/2875a6d085557a7d91995983dfd8a8de7246cd1b))


### Bug Fixes

* **api:** send an explicit null to clear a due date through the generated client ([5610371](https://github.com/Heliopsy/tix-mobile/commit/5610371d12eadda4e520b5caa15444c73e74a09b))
* hold a local engine awake while a request is in flight ([b8dd671](https://github.com/Heliopsy/tix-mobile/commit/b8dd67160171eed18779ad07c28cf65353f02b26))
* read the keyguard host category from AppWidgetProviderInfo ([690c7c9](https://github.com/Heliopsy/tix-mobile/commit/690c7c93be5b27fd6e8f549ddfe6c43df2f49da6))


### Dependencies

* leave All files access out of the Play bundle ([d0cbd14](https://github.com/Heliopsy/tix-mobile/commit/d0cbd14e5e44d534d6479090f343af36366c506b))
* pin tix with the event poll endpoint ([a37441a](https://github.com/Heliopsy/tix-mobile/commit/a37441ae696d43e93d80a14b8481bd08eb743f6b))
* regenerate the session provider hash ([024658d](https://github.com/Heliopsy/tix-mobile/commit/024658d67ee270c939560285ecac5a5de1776ecd))

## [0.4.0](https://github.com/Heliopsy/tix-mobile/compare/v0.3.0...v0.4.0) (2026-11-08)


### Features

* an About screen with versions, project links and a bug report ([1704a24](https://github.com/Heliopsy/tix-mobile/commit/1704a244f74d08df42aa915509e6c54ea0eac1b7))
* an OLED black theme, and the system theme can go black too ([a7692c8](https://github.com/Heliopsy/tix-mobile/commit/a7692c8a1af0e5339bb73daa43e8b0a700d706b6))
* board, lanes, filters, saved filters, My work and bulk actions ([b158bc6](https://github.com/Heliopsy/tix-mobile/commit/b158bc65fc128db40e15877c3290f738bce8ae02))
* edit every task attribute from the task screen ([36ae082](https://github.com/Heliopsy/tix-mobile/commit/36ae082396e452e12571425ac0aef5a7c2b580e5))
* French and German for quick actions, templates, the inbox and notifications ([2c70002](https://github.com/Heliopsy/tix-mobile/commit/2c7000215f1c815064ab9067a1a9689e8ffe5045))
* French and German for the board, filters and bulk actions ([436906b](https://github.com/Heliopsy/tix-mobile/commit/436906bb64d7569d3df298b40e96c2f43c1937e6))
* French and German, with a test that keeps every language complete ([bc0f024](https://github.com/Heliopsy/tix-mobile/commit/bc0f0246c9e1c9dd5a42ba0599e51e37257330c3))
* inbox with live updates, local notifications and personal channels ([4dafa22](https://github.com/Heliopsy/tix-mobile/commit/4dafa22ea64ada1f139d953488538e7a01b9d369))
* switch to OLED black from the command palette ([4df795c](https://github.com/Heliopsy/tix-mobile/commit/4df795cb07e38e4750c5d82152ff554aa7bba0f9))
* **tasks:** keep an edit when the task changes elsewhere and offer Reload ([e839186](https://github.com/Heliopsy/tix-mobile/commit/e8391864feea46e73d0100c155ac8224be7f8bca))
* templates, quick add from anywhere, share intake and a global command palette ([a70d331](https://github.com/Heliopsy/tix-mobile/commit/a70d331fe6f805b451159c79881054500b9f128a))
* the project list's New task opens the shared quick add ([1b17878](https://github.com/Heliopsy/tix-mobile/commit/1b178785317c4e946aa83fc038fc97bbf8474489))


### Bug Fixes

* **tasks:** refresh listings after a quick add from the shared sheet ([094c390](https://github.com/Heliopsy/tix-mobile/commit/094c390d3a4130303511cb5da56a6a6fe22be69e))
* **tasks:** resync the list when a bulk undo is refused ([4f79a07](https://github.com/Heliopsy/tix-mobile/commit/4f79a07a8b5d572cf983193b722beb2a4b478244))

## [0.3.0](https://github.com/Heliopsy/tix-mobile/compare/v0.2.0...v0.3.0) (2026-11-08)


### Features

* generate the tix API client from the spec tix.lock pins ([8e5dbcb](https://github.com/Heliopsy/tix-mobile/commit/8e5dbcb5934ddaea7f3c627b7215863468b85363))
* list only the licences of what ships ([4578a1a](https://github.com/Heliopsy/tix-mobile/commit/4578a1ab7babf8fa8b37f6d29a045e32aac903aa))
* restyle the screens with the design system ([725be29](https://github.com/Heliopsy/tix-mobile/commit/725be29d09b2824995f403b33cdd6d822496ac5d))
* run local databases on the embedded tix engine ([9fe15b0](https://github.com/Heliopsy/tix-mobile/commit/9fe15b0233d125dc1a6876bf27a94d1fdb84c198))
* tix design tokens, the tenant accent and a component library ([30e332e](https://github.com/Heliopsy/tix-mobile/commit/30e332e308dd3ac4b3be1367e2c468ea6adac918))


### Bug Fixes

* leave unconditional public domain dedications off the Licenses page ([ab3063c](https://github.com/Heliopsy/tix-mobile/commit/ab3063cfeb000a1af3d8c798f69787385bedf4bf))

## [0.2.0](https://github.com/Heliopsy/tix-mobile/compare/v0.1.0...v0.2.0) (2026-11-08)


### Features

* several instances, sign-in and switching between tenants ([b1725e1](https://github.com/Heliopsy/tix-mobile/commit/b1725e11dd1bb5f984c997f51d8fcff46ed29f51))
* show the tix mark on the connect screen and in About ([d0e712d](https://github.com/Heliopsy/tix-mobile/commit/d0e712d70c9adf3376ab1e37ed019dfa6e11d34b))
* tix icons, launch screens and name on every platform ([5ae9aeb](https://github.com/Heliopsy/tix-mobile/commit/5ae9aebfa140ac0d34394bcfd834f33659879b89))


### Dependencies

* **android:** ship one APK per ABI instead of a universal APK ([3a47f36](https://github.com/Heliopsy/tix-mobile/commit/3a47f36f8366565da3190a0b9252774bf70dbb9d))

## 0.1.0 (2026-11-08)


### Features

* connect, browse projects and tasks, quick add and settings ([4ec1d0a](https://github.com/Heliopsy/tix-mobile/commit/4ec1d0ab119c8f1538169a68a4c95253cb9e9fa4))
* **data:** tix API client, models and repositories ([9b7a768](https://github.com/Heliopsy/tix-mobile/commit/9b7a7688d1abd7df81671c0b64be5e4ed57f5bcf))


### Dependencies

* add the justfile and pin the gate tools ([657388d](https://github.com/Heliopsy/tix-mobile/commit/657388de74e5708b4838f052d0be6678d08b620a))
* **android:** sign release builds from env or key.properties ([873d7a1](https://github.com/Heliopsy/tix-mobile/commit/873d7a16b7c6070c00c0b81d6863489ddcba0759))
* pin the app stack, strict lints and codegen config ([fd3c94a](https://github.com/Heliopsy/tix-mobile/commit/fd3c94aea6a4c61ee86cf5bddf24b924e16b0aaf))
* run dart analyze for analyzer plugins, drop removed build_runner flag ([9f6ba61](https://github.com/Heliopsy/tix-mobile/commit/9f6ba6134284ecbb7f126ae5bb20521ad7996b0c))
