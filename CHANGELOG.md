# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.11.0](https://github.com/dmnktoe/httpjpg-xcode/compare/v1.10.0...v1.11.0) (2026-12-15)


### Added

* adapt to iPhone Duo, add an iPad layout and a Mac reader ([#168](https://github.com/dmnktoe/httpjpg-xcode/issues/168)) ([b1f2705](https://github.com/dmnktoe/httpjpg-xcode/commit/b1f270528899712a2005578dc46c1f991a05cb1e))
* **status:** show the spotify line the site now serves ([#178](https://github.com/dmnktoe/httpjpg-xcode/issues/178)) ([6bf6967](https://github.com/dmnktoe/httpjpg-xcode/commit/6bf69670c8f2ad03ba7d0ea6cf7916580ba84557))


### Fixed

* **status:** count the folded status lines only once they have loaded ([#180](https://github.com/dmnktoe/httpjpg-xcode/issues/180)) ([a10a876](https://github.com/dmnktoe/httpjpg-xcode/commit/a10a87629b309510fcc4c3b4a5a873756087338a))
* **status:** size the status sheet to its readout so it does not scroll ([#179](https://github.com/dmnktoe/httpjpg-xcode/issues/179)) ([58757ec](https://github.com/dmnktoe/httpjpg-xcode/commit/58757ecf9f0f332e1e1b4ba840610a41322ba19e))


### Dependencies

* update dependency telemetrydeck/swiftsdk to from: "2.14.3" ([#176](https://github.com/dmnktoe/httpjpg-xcode/issues/176)) ([73c212f](https://github.com/dmnktoe/httpjpg-xcode/commit/73c212f50c8d00453be590f44e697e1823215c9b))

## [1.10.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.9.0...v1.10.0) (2026-12-11)


### Added

* **feed:** drop the wordmark and set the counters on glass ([#157](https://github.com/dmnktoe/httpjpg-ios/issues/157)) ([d87af1b](https://github.com/dmnktoe/httpjpg-ios/commit/d87af1b2c79283b86fd01131c7e399c6fad46934))
* **feed:** edit a post in a sheet that shows it, and load with Battlelog's bars ([#162](https://github.com/dmnktoe/httpjpg-ios/issues/162)) ([db398b5](https://github.com/dmnktoe/httpjpg-ios/commit/db398b519e2d8389fc9e67c4604e904eefde40a8))
* **feed:** give grid tracks their artwork and a corner note, like the web ([#155](https://github.com/dmnktoe/httpjpg-ios/issues/155)) ([098e6f0](https://github.com/dmnktoe/httpjpg-ios/commit/098e6f0fb68cf61c068526e9bc821dbad44df7b9))
* **lightbox:** page, zoom and swipe images away in a native lightbox ([#163](https://github.com/dmnktoe/httpjpg-ios/issues/163)) ([7e7b3bf](https://github.com/dmnktoe/httpjpg-ios/commit/7e7b3bf52a0f3252544f1c59a2e51549e6cb5d9d))
* say how long to wait when the site or the model is busy ([#154](https://github.com/dmnktoe/httpjpg-ios/issues/154)) ([3029642](https://github.com/dmnktoe/httpjpg-ios/commit/3029642670e7b3695611863e90161c70b07df082))
* upload feed videos to the site's R2 bucket when it says so ([#156](https://github.com/dmnktoe/httpjpg-ios/issues/156)) ([c36dcd0](https://github.com/dmnktoe/httpjpg-ios/commit/c36dcd0c3f4756909ed6b96091be6fe87c202696))
* **work:** follow the site's work tags ([#167](https://github.com/dmnktoe/httpjpg-ios/issues/167)) ([867ed00](https://github.com/dmnktoe/httpjpg-ios/commit/867ed0044e7ca5a21682723f74eb144c63d34ffb))


### Fixed

* **feed:** tell a refused storyblok token apart from a wrong publish token ([#175](https://github.com/dmnktoe/httpjpg-ios/issues/175)) ([82283e0](https://github.com/dmnktoe/httpjpg-ios/commit/82283e0173aad2ddce8786d73d6904e36898d52d))
* **info:** keep the status sheet's divider clear of the grabber ([#172](https://github.com/dmnktoe/httpjpg-ios/issues/172)) ([2e5587d](https://github.com/dmnktoe/httpjpg-ios/commit/2e5587d0c2c16e316beb412d77830012a02cd622))
* **lightbox:** keep the chrome hidden until the cover is gone ([#166](https://github.com/dmnktoe/httpjpg-ios/issues/166)) ([abe7842](https://github.com/dmnktoe/httpjpg-ios/commit/abe78423bfb57046fdd80735642e6a15dc45eb97))
* **status:** keep the half-height sheet without scrolling ([#173](https://github.com/dmnktoe/httpjpg-ios/issues/173)) ([982521f](https://github.com/dmnktoe/httpjpg-ios/commit/982521f3c6a09cab879c0595ce55c7a5c48be08d))
* **ui:** keep a tight headline's descenders inside its frame ([#164](https://github.com/dmnktoe/httpjpg-ios/issues/164)) ([8e4eeed](https://github.com/dmnktoe/httpjpg-ios/commit/8e4eeede9e8c6e096c0e6c646fa2e7d5cefdcadb))
* **work:** show the copyright in the work list's card slider ([#171](https://github.com/dmnktoe/httpjpg-ios/issues/171)) ([8588853](https://github.com/dmnktoe/httpjpg-ios/commit/85888533997608e7973590fc64211c0c0bc9c290))


### Changed

* **feed:** a hairline ring around the profile avatar ([#165](https://github.com/dmnktoe/httpjpg-ios/issues/165)) ([ab60ef8](https://github.com/dmnktoe/httpjpg-ios/commit/ab60ef888b06aa885c0afff4680753448fe6ff5a))
* **status:** read the scrobble line from ListenBrainz ([#160](https://github.com/dmnktoe/httpjpg-ios/issues/160)) ([9220c77](https://github.com/dmnktoe/httpjpg-ios/commit/9220c777e4e000c748dd0b78d3ab7cc13a022b49))

## [1.9.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.8.0...v1.9.0) (2026-11-27)


### Added

* add the feed tab with a composer ([#148](https://github.com/dmnktoe/httpjpg-ios/issues/148)) ([93abf9a](https://github.com/dmnktoe/httpjpg-ios/commit/93abf9ae46eb4d457b33e8687e9154275a3797b9))
* add the feed's profile header and upload turned photos upright ([#151](https://github.com/dmnktoe/httpjpg-ios/issues/151)) ([9c4154b](https://github.com/dmnktoe/httpjpg-ios/commit/9c4154b6caf8272c1eefb67b16ce762a156bcc27))
* fold older footer status lines into the status sheet ([#147](https://github.com/dmnktoe/httpjpg-ios/issues/147)) ([f1511ab](https://github.com/dmnktoe/httpjpg-ios/commit/f1511ab7a661270e98d9a55517be858d8d627575))
* rework the feed tab — grid, author, likes, editing, video, and photos on the TV ([#150](https://github.com/dmnktoe/httpjpg-ios/issues/150)) ([3587189](https://github.com/dmnktoe/httpjpg-ios/commit/358718912d77144479b039a49d3d956b2ea7c8e6))
* **status:** bring Last.fm, Steam, YouTube, GitHub and Reddit to every surface as pixel art ([#144](https://github.com/dmnktoe/httpjpg-ios/issues/144)) ([e75993c](https://github.com/dmnktoe/httpjpg-ios/commit/e75993ccd81a2a0b3122f0abf98b88886be20982))


### Fixed

* keep the ask answer in view and the status lines even ([#153](https://github.com/dmnktoe/httpjpg-ios/issues/153)) ([774fb58](https://github.com/dmnktoe/httpjpg-ios/commit/774fb58bfa6dc415f201b3c116b06c12c0f7dcd8))
* open the composer with its publish client in hand ([#149](https://github.com/dmnktoe/httpjpg-ios/issues/149)) ([b555ca5](https://github.com/dmnktoe/httpjpg-ios/commit/b555ca57686183245a178caf1cbd699647b6168d))
* take the feed widget and the readme off the old feed page ([#152](https://github.com/dmnktoe/httpjpg-ios/issues/152)) ([5245fca](https://github.com/dmnktoe/httpjpg-ios/commit/5245fca523e4c115f085528002ca936246896233))


### Changed

* fill tag chips instead of outlining them ([#145](https://github.com/dmnktoe/httpjpg-ios/issues/145)) ([b1920f9](https://github.com/dmnktoe/httpjpg-ios/commit/b1920f912e8bad67fb9b10f24470b3f5f5379ba2))

## [1.8.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.7.1...v1.8.0) (2026-11-24)


### Added

* **status:** open the status widget in a sheet under a rainbow beam ([#143](https://github.com/dmnktoe/httpjpg-ios/issues/143)) ([3a57889](https://github.com/dmnktoe/httpjpg-ios/commit/3a57889195945d57df288e0beafff19d227f2822))


### Fixed

* **design-system:** bring back the soft top scroll edge ([#140](https://github.com/dmnktoe/httpjpg-ios/issues/140)) ([168fba9](https://github.com/dmnktoe/httpjpg-ios/commit/168fba96529f6315b0d87ef5a5aa37b0b92f1a0f))
* **nav:** cross-dissolve tab switches from a snapshot ([#142](https://github.com/dmnktoe/httpjpg-ios/issues/142)) ([f4fd8da](https://github.com/dmnktoe/httpjpg-ios/commit/f4fd8da9e1164cfa8917edda10312fb5b876e6c0))

## [1.7.1](https://github.com/dmnktoe/httpjpg-ios/compare/v1.7.0...v1.7.1) (2026-11-18)


### Changed

* **status:** drop the crest address the site no longer sends ([#138](https://github.com/dmnktoe/httpjpg-ios/issues/138)) ([43b2ac1](https://github.com/dmnktoe/httpjpg-ios/commit/43b2ac15a56313e6e45f58cc5b72e976278e22f2))

## [1.7.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.6.0...v1.7.0) (2026-11-17)


### Added

* **info:** use the web's images in the footer status lines ([#133](https://github.com/dmnktoe/httpjpg-ios/issues/133)) ([28d7bc3](https://github.com/dmnktoe/httpjpg-ios/commit/28d7bc38a877ea6e90eb524f40051a9d286459bd))
* **status:** draw a Schalke crest the site hands over as an address ([#134](https://github.com/dmnktoe/httpjpg-ios/issues/134)) ([725b668](https://github.com/dmnktoe/httpjpg-ios/commit/725b668560e9cdfa8a743e23d1d242c948bc1ed3))
* **status:** show the next Schalke match in the s04 line ([#130](https://github.com/dmnktoe/httpjpg-ios/issues/130)) ([28e8939](https://github.com/dmnktoe/httpjpg-ios/commit/28e89391370016e64266b11a44079cb3981c61d5))


### Fixed

* **design-system:** pin the status bar to the page theme ([#135](https://github.com/dmnktoe/httpjpg-ios/issues/135)) ([0086071](https://github.com/dmnktoe/httpjpg-ios/commit/0086071aeef632e39f71b81269d03269d755250a))


### Changed

* **design-system:** drop the top scroll edge blur ([#132](https://github.com/dmnktoe/httpjpg-ios/issues/132)) ([19103bd](https://github.com/dmnktoe/httpjpg-ios/commit/19103bd59602cfea67b54d74802bf305b1eea15d))
* **info:** fade the footer graffiti in dark mode ([#131](https://github.com/dmnktoe/httpjpg-ios/issues/131)) ([f6fe4ae](https://github.com/dmnktoe/httpjpg-ios/commit/f6fe4ae4d09a82d8b4c60abf2893cc2cbc22b2ac))

## [1.6.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.5.0...v1.6.0) (2026-11-15)


### Added

* **status:** add the Schalke 04 line to the footer and the status widget ([#126](https://github.com/dmnktoe/httpjpg-ios/issues/126)) ([9bcb716](https://github.com/dmnktoe/httpjpg-ios/commit/9bcb716928f26b6c6b432e0024215a6f867ae5b0))
* **status:** sort the status widget newest first ([#128](https://github.com/dmnktoe/httpjpg-ios/issues/128)) ([f733383](https://github.com/dmnktoe/httpjpg-ios/commit/f733383cddf3ee4924c093d32f8d4fb3c8dbad62))
* **tv:** add an Apple TV app with a gallery, feed and Top Shelf ([#125](https://github.com/dmnktoe/httpjpg-ios/issues/125)) ([d9e3557](https://github.com/dmnktoe/httpjpg-ios/commit/d9e3557cf4f65f185c662b9b3bed0a5bf8d3c4c8))


### Changed

* **search:** draw the answer panel's glow with BorderBeam ([#127](https://github.com/dmnktoe/httpjpg-ios/issues/127)) ([c132602](https://github.com/dmnktoe/httpjpg-ios/commit/c132602f276c0731e695fb4544c1026493e82dc4))
* **widgets:** turn the contact sheet into a captioned work grid ([#124](https://github.com/dmnktoe/httpjpg-ios/issues/124)) ([6903433](https://github.com/dmnktoe/httpjpg-ios/commit/6903433761c01cb394cdcc0673a636ae5c7bbde8))


### Dependencies

* update dependency node to v26 ([#120](https://github.com/dmnktoe/httpjpg-ios/issues/120)) ([f06a0b3](https://github.com/dmnktoe/httpjpg-ios/commit/f06a0b3d7f11b63e9a40cd633329c23f8097f2b1))
* update dependency storyblok/storyblok-swift to v2 ([#122](https://github.com/dmnktoe/httpjpg-ios/issues/122)) ([78a9759](https://github.com/dmnktoe/httpjpg-ios/commit/78a97597cb48153f7c9957f871cc9608b8de3f35))

## [1.5.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.4.1...v1.5.0) (2026-10-27)


### Added

* **info:** retitle the info screen "readme" ([#114](https://github.com/dmnktoe/httpjpg-ios/issues/114)) ([75a3fa5](https://github.com/dmnktoe/httpjpg-ios/commit/75a3fa5f9cdb0e48afdcb27667ef95fb232d79e3))


### Fixed

* **nav:** fade only the incoming tab on a switch ([#115](https://github.com/dmnktoe/httpjpg-ios/issues/115)) ([42cdb6a](https://github.com/dmnktoe/httpjpg-ios/commit/42cdb6a4a882bdf74c9fff432536c18735cac6f4))
* **nav:** pin the toolbar glyph colour inside prominent glass ([#117](https://github.com/dmnktoe/httpjpg-ios/issues/117)) ([6dde90d](https://github.com/dmnktoe/httpjpg-ios/commit/6dde90debc7ec588d03c2b7c7e1e3aa9d3bafbb8))
* **search:** drop the query field's stroke and match the ask pill to it ([#119](https://github.com/dmnktoe/httpjpg-ios/issues/119)) ([62e2913](https://github.com/dmnktoe/httpjpg-ios/commit/62e2913a145fc76004de19778eb255b0af0d2119))
* **search:** one results-card fill for both sheet heights ([#112](https://github.com/dmnktoe/httpjpg-ios/issues/112)) ([cb7eb5e](https://github.com/dmnktoe/httpjpg-ios/commit/cb7eb5e92e7b9150f2f9ff89dfd2b514fd46cc24))


### Changed

* **search:** lime mono prompt in a native glass query field ([#118](https://github.com/dmnktoe/httpjpg-ios/issues/118)) ([5f9af63](https://github.com/dmnktoe/httpjpg-ios/commit/5f9af63fc052849250abb771d967bff84735199a))


### Dependencies

* update dependency pointfreeco/swift-snapshot-testing to from: "1.19.7" ([#116](https://github.com/dmnktoe/httpjpg-ios/issues/116)) ([b2c2e95](https://github.com/dmnktoe/httpjpg-ios/commit/b2c2e95fba3aaf634f2f7adb920b10996806a10d))

## [1.4.1](https://github.com/dmnktoe/httpjpg-ios/compare/v1.4.0...v1.4.1) (2026-10-19)


### Fixed

* **search:** tint the results card on the full-height sheet ([#110](https://github.com/dmnktoe/httpjpg-ios/issues/110)) ([c923f18](https://github.com/dmnktoe/httpjpg-ios/commit/c923f18679eeb06fdeb6345cbb0e382664c078d0))

## [1.4.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.3.0...v1.4.0) (2026-10-18)


### Added

* **nav:** liquid glass tab bar and a native info title ([#107](https://github.com/dmnktoe/httpjpg-ios/issues/107)) ([b264791](https://github.com/dmnktoe/httpjpg-ios/commit/b264791d619861db317e8f28621657b8c055fa6a))
* **search:** precise highlighting and tappable, cited-only sources ([#106](https://github.com/dmnktoe/httpjpg-ios/issues/106)) ([8ce166f](https://github.com/dmnktoe/httpjpg-ios/commit/8ce166f5cd348c84e7fa4577fae7e721dd037ade))

## [1.3.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.2.0...v1.3.0) (2026-10-18)


### Added

* **search:** polish the ask/search sheet ([#99](https://github.com/dmnktoe/httpjpg-ios/issues/99)) ([3e81a01](https://github.com/dmnktoe/httpjpg-ios/commit/3e81a01d66feecbb24371c18e843591ac8f6312c))


### Fixed

* **divider:** paint ascii dividers at full strength ([#97](https://github.com/dmnktoe/httpjpg-ios/issues/97)) ([320044d](https://github.com/dmnktoe/httpjpg-ios/commit/320044dc7f41f613c3dc2d6cf15c0bda5f1d086d))
* **richtext:** render Storyblok tables instead of dropping them ([#98](https://github.com/dmnktoe/httpjpg-ios/issues/98)) ([5eb385e](https://github.com/dmnktoe/httpjpg-ios/commit/5eb385e32689fd0274cc23a2d8a57cea29ef58b8))
* **search:** let results scroll beneath the sheet header ([#105](https://github.com/dmnktoe/httpjpg-ios/issues/105)) ([3b577c2](https://github.com/dmnktoe/httpjpg-ios/commit/3b577c2b9b84469e4acb66c2e2566edd12237d2b))
* **work:** keep the masthead from shifting when content loads ([#104](https://github.com/dmnktoe/httpjpg-ios/issues/104)) ([39c8614](https://github.com/dmnktoe/httpjpg-ios/commit/39c861415b1e60ff38f5f948390d25ea5846e397))


### Tooling

* derive the build number from the repository's commit count ([#103](https://github.com/dmnktoe/httpjpg-ios/issues/103)) ([d6941e8](https://github.com/dmnktoe/httpjpg-ios/commit/d6941e85576cbaa64399e723eb337b29d6b7ad34))
* raise the simulator app-size baseline to 82744 KiB ([#101](https://github.com/dmnktoe/httpjpg-ios/issues/101)) ([68aba1b](https://github.com/dmnktoe/httpjpg-ios/commit/68aba1b4c8bb9eb739e2d36d6f4949d7ed73e5a4))

## [1.2.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.1.0...v1.2.0) (2026-10-13)


### Added

* **layout:** responsive spacing, container, grid, prose width ([#90](https://github.com/dmnktoe/httpjpg-ios/issues/90)) ([ab4dce7](https://github.com/dmnktoe/httpjpg-ios/commit/ab4dce784df9ebdda9c13390f648f0133fae6ba8))

## [1.1.0](https://github.com/dmnktoe/httpjpg-ios/compare/v1.0.2...v1.1.0) (2026-10-13)


### Added

* **divider:** honor CMS thickness ([#88](https://github.com/dmnktoe/httpjpg-ios/issues/88)) ([1827845](https://github.com/dmnktoe/httpjpg-ios/commit/1827845d9cd062ffd1bddbd48c44d25a67893f24))
* native Ask · Search command palette with Liquid Glass ([#86](https://github.com/dmnktoe/httpjpg-ios/issues/86)) ([657cb57](https://github.com/dmnktoe/httpjpg-ios/commit/657cb57bc8676f77e6c2d0fcab2a3e21e0622080))
* **slideshow:** enable swipe on fade carousel ([#87](https://github.com/dmnktoe/httpjpg-ios/issues/87)) ([a5594a5](https://github.com/dmnktoe/httpjpg-ios/commit/a5594a576a7fd052918e8a827dfbf452e6e72743))
* **work_list:** honor gap, responsive columns, divider chrome ([#89](https://github.com/dmnktoe/httpjpg-ios/issues/89)) ([a455cde](https://github.com/dmnktoe/httpjpg-ios/commit/a455cdec1a1ac9fbe33a53128b9e988bce2bca01))


### Fixed

* **ui:** keep external ↗ as text instead of ↗️ emoji ([#91](https://github.com/dmnktoe/httpjpg-ios/issues/91)) ([87fb7fe](https://github.com/dmnktoe/httpjpg-ios/commit/87fb7fe7308294b85b2476368f16f366d6ef9db3))
* **widgets:** keep photos full-color under iOS tinted home screen ([#81](https://github.com/dmnktoe/httpjpg-ios/issues/81)) ([94f3172](https://github.com/dmnktoe/httpjpg-ios/commit/94f31725a76ca9863f1ac293b86046f6249bcc70))
* **xcode:** pin Package.resolved and DEVELOPMENT_TEAM ([#93](https://github.com/dmnktoe/httpjpg-ios/issues/93)) ([71db5c4](https://github.com/dmnktoe/httpjpg-ios/commit/71db5c44bc8718f169778cba290e4c4a0034dcd0))


### Changed

* remove redundant comments and dead code ([#94](https://github.com/dmnktoe/httpjpg-ios/issues/94)) ([306fedd](https://github.com/dmnktoe/httpjpg-ios/commit/306fedd9452d11502cb61971489608ba126f3aea))


### Tooling

* simulator tooling without a developer account ([#77](https://github.com/dmnktoe/httpjpg-ios/issues/77)) ([3ec0ec1](https://github.com/dmnktoe/httpjpg-ios/commit/3ec0ec180a20a69331615a355cd0d3ea078c0266))
* **snapshots:** pin render scale for macos-26 runners ([#95](https://github.com/dmnktoe/httpjpg-ios/issues/95)) ([f78ba41](https://github.com/dmnktoe/httpjpg-ios/commit/f78ba41c539db6c187cd9eeaec4ff42666c4b1d8))


### Dependencies

* pin dependencies ([#83](https://github.com/dmnktoe/httpjpg-ios/issues/83)) ([9e744e4](https://github.com/dmnktoe/httpjpg-ios/commit/9e744e4a5bee147d108d511c962533a44d6a2c5d))
* update dependency storyblok/storyblok-swift to v1 ([#92](https://github.com/dmnktoe/httpjpg-ios/issues/92)) ([271b112](https://github.com/dmnktoe/httpjpg-ios/commit/271b11297a817c8cad8c3ecb8a3688fab27c76f6))
* update swift packages ([#84](https://github.com/dmnktoe/httpjpg-ios/issues/84)) ([ce25bbd](https://github.com/dmnktoe/httpjpg-ios/commit/ce25bbdb6e72b262bb9f4264cc397360270d6a39))

## [1.0.2](https://github.com/dmnktoe/httpjpg-ios/compare/v1.0.1...v1.0.2) (2026-09-22)


### Tooling

* empty release-please component so merged release PRs tag ([#79](https://github.com/dmnktoe/httpjpg-ios/issues/79)) ([ca8519a](https://github.com/dmnktoe/httpjpg-ios/commit/ca8519a6df5c719cedfdb8cad5114a3964af8f6f))

## [1.0.1](https://github.com/dmnktoe/httpjpg-ios/compare/v1.0.0...v1.0.1) (2026-09-22)


### Fixed

* **ios:** drop stray vertical margin on pre code blocks ([#73](https://github.com/dmnktoe/httpjpg-ios/issues/73)) ([6e1a2f1](https://github.com/dmnktoe/httpjpg-ios/commit/6e1a2f16490215211bf2dbfcaab3ab2ccfc4a340))


### Tooling

* plastic README badges + iOS pull request template ([#74](https://github.com/dmnktoe/httpjpg-ios/issues/74)) ([d2eabba](https://github.com/dmnktoe/httpjpg-ios/commit/d2eabbaa14dab623a7c3dcf66153f2284d4c68cb))
* skip Blok registry and Build & test on release PRs ([#78](https://github.com/dmnktoe/httpjpg-ios/issues/78)) ([37d8c4e](https://github.com/dmnktoe/httpjpg-ios/commit/37d8c4ef54320607c4fb90ca79e4df80f05a96b5))

## [1.0.0](https://github.com/dmnktoe/httpjpg-ios/releases/tag/v1.0.0) (2026-09-22)

### Added

* Native SwiftUI reader for the httpjpg.com portfolio (Storyblok, widgets, watchOS companion)
