# Changelog

## [1.2.1](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.2.0...v1.2.1) (2026-12-30)


### Features

* Grey out Healthstones icon when Healthstones are not in the bag. ([6d00a15](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/6d00a15b626747ebc840f769b5beb35c3bee83ea))

## [1.2.0](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.1.1...v1.2.0) (2026-12-19)


### Features

* Add custom trackers to Blizzard's Cooldown Manager native menu. You can now drag and drop them where you want them! (This was painful to implement) ([c6fd065](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/c6fd0654f25f5bd0ff1e9a1cf6dcbabe91adfed3))
* Add support for spec multiple with custom tracker positions. The trackers themeselves are profile based but their position in the Cooldown Manager depends on your spec to emulate Blizzard behavior. ([dac12eb](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/dac12eb0c24f0f0f7beadc548ac5b7b3a42b20cc))

## [1.1.1](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.1.0...v1.1.1) (2026-12-19)


### Bug Fixes

* Add toggle to hide enabled equipped items trackers when item slot doesn't have an on use effect. ([9b32d95](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/9b32d9540ac7f5cbc104faf38b9b944bed46ebb4))

## [1.1.0](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.0.2...v1.1.0) (2026-12-19)


### Features

* Add custom tracking for toys ([4737b17](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/4737b172097c732736350ce06f14fcd1f842d9df))
* Add opacity setting for resource bars ([eef8eeb](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/eef8eeb3e35000c3b1b62f9d2eefc957eeef6c67))


### Bug Fixes

* Correct some visual inconsistencies with custom trackers ([d72cb09](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/d72cb09b3b3de208fb1468e1d82f0bf3dca0e096))

## [1.0.2](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.0.1...v1.0.2) (2026-12-02)


### Bug Fixes

* Bump interface version ([2b9c345](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/2b9c345c5aaf7b8720628bb7603c2f581a4310b6))
* Bump interface version ([d95029d](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/d95029dd6027e477359bc208d18197fd1981b320))

## [1.0.1](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/compare/v1.0.0...v1.0.1) (2026-11-09)


### Bug Fixes

* Add project ID ([fb07e81](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/fb07e813e156a5b409d910b0261729915c42e27c))

## 1.0.0 (2026-11-09)


### Features

* Add CI/CD Pipeline ([2036693](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/203669394c4ef16a8709928e9cc8660b066f8bc4))
* Add custom trackers ([db2ff57](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/db2ff57821757f0b072a55b0c52c882f28150d5f))
* Add spellbook chest for custom spell trackers ([97cfe66](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/97cfe66a2cfc3759cf3c58ac516aa3e7224b5b3a))
* Bag items added as trackeable cooldowns ([d95e459](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/d95e459dfc7285e85243606ba914fb370d77292a))
* Buttojn skinning ([a9a37ac](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/a9a37acf039dfe19c341d8d7e64529fb7998dfd1))
* Can choose to display partial shards ([47811e6](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/47811e6cadabb6d6e119bfaaeb7ae171a9e7f859))
* Create base hooks for the cooldown viewer and safe updates ([b2d743e](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/b2d743e1a32d8b844ae67744da7757c51a10acf7))
* Create Layout and Options for positions ([e5b9cf2](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/e5b9cf28c2b0e6196df7d53301c1d3fd11fbaee1))
* Create Resources.lua to hook into the cast bar, class bar and power bar ([fa6cddd](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/fa6cddde96bc52985614afb9fa11bab3d2be996e))
* Custom glows ([5f2f9cd](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/5f2f9cd4d8cee7eeb3dec8e2a018a2d20cdda5b0))
* Healthstone stack counter ([d800bb8](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/d800bb831944815a46e3e72a369ae692bad2ede7))
* more custom glows ([ff7ad1d](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/ff7ad1d379746b81dfb2c0ac8878411b1b8e31fb))
* Option for bar heights ([7472d2f](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/7472d2f18152ac43ddded8e16dbb85255fefdfb1))
* Option to display mana bar along primary power bar ([7392b7f](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/7392b7f9def5de29d711a8a46193d7ece411888c))
* Ready Flash for custom trackers and custom trackers respect tooltip display settings of their respective viewers ([06e61af](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/06e61af82fd9dbabc849a2a15bf4790e36d5e40e))
* Skin resource bars ([8ed2cde](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/8ed2cdef075cf2c21c14b010b088cdcb684a4044))
* Text shadows ([12b40af](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/12b40af6495c2a9baf4e0b8815daf932b06604d4))


### Bug Fixes

* Better defaults ([0b86de9](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/0b86de949fd547619c65e6ab28f23545f528b485))
* CI ([c407af5](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/c407af55937417277ec108773d199ddb271ff9cb))
* CI ([1bb7821](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/1bb78210a260df684134f11beaf0062da318fd0e))
* Correct library load order ([716f7dd](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/716f7dd0669b3d5fb8e421c13a822a5b02102bd4))
* Do not calculate shared borders in combat and exclude ever changing elements from calculation ([f67265c](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/f67265c20067ee8f426a53c9d9539fdfa1aff483))
* fix various bugs ([804c1a3](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/804c1a37d80a83de9594adf71356055a5d75d041))
* Flatten file structure ([6881a32](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/6881a32adba4e448dc3c2cf0f9d3b8400f9f19d0))
* Icon glow inset accounts for shared borders ([555e46d](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/555e46d3618efdd391ce804457defbf73f1f1a9c))
* Improve memory usage ([50a8dba](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/50a8dba71c7574d82b351e2c2ddf05e9ef887f68))
* Improve performance ([a440aed](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/a440aed007e225b1b4b2ac636708a347080cfccb))
* Reduce cpu usage by removing idle work ([a2b259e](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/a2b259e4371eae792a56680a63efa9d9016e1056))
* Refactor custom glows ([13e05be](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/13e05be4e505a32a9584af3622ce287ad863b03c))
* Remove text shadows from icons ([98e1fe9](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/98e1fe9dce829d4eb1eb1b74e734ae0b0647a67c))
* Various optimisations ([e9bd376](https://github.com/Ranoth/Ranoth-s-Cooldown-Manager/commit/e9bd376dd0637047d7da6ac7511685cf1ee4adf2))
