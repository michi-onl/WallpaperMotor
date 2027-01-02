# WallpaperMotor

This is my development copy of [WallpaperMachine](https://github.com/MMFoundation/WallpaperMachine), the free Mac app that plays Wallpaper Engine wallpapers, with all my changes applied. I use it every day on my own Mac.

If you just want the app, get it from [upstream](https://github.com/MMFoundation/WallpaperMachine/releases/latest). I don't publish downloads here or offer support. [Upstream's README](../README.md) explains what the app does.

## What differs from upstream

<!-- changes:start -->
Based on upstream [main (b3fb99c)](https://github.com/MMFoundation/WallpaperMachine/commit/b3fb99cca59045fe6d881c0ee140951b59b3326d).

| Change | Branch | Upstream |
|---|---|---|
| Own name, bundle IDs and build script, without upstream's update feed | [`wallpapermotor-base`](https://github.com/michi-onl/WallpaperMotor/compare/main...wallpapermotor-base) | Stays here |
| Keep layout and preset IDs when a sync pull replaces them | [`fix/keep-ids-on-sync`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/keep-ids-on-sync) | Not proposed yet |
| Keep the wallpaper on screen across a restart | [`fix/keep-wallpaper-across-restart`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/keep-wallpaper-across-restart) | Not proposed yet |
| Remove unreachable code | [`refactor/remove-dead-code`](https://github.com/michi-onl/WallpaperMotor/compare/main...refactor/remove-dead-code) | Not proposed yet |
| Subscribe to the selected wallpapers on Steam | [`feat/bulk-subscribe`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/bulk-subscribe) | Not proposed yet |
| Let a Focus filter change all displays | [`feat/focus-all-displays`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/focus-all-displays) | Not proposed yet |
| Sort wallpapers into playlists by mood and for work | [`feat/mood-playlists`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/mood-playlists) | Not proposed yet |
| Show the current wallpaper on a mirror that is plugged back in | [`fix/stale-mirror-on-replug`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/stale-mirror-on-replug) | Not proposed yet |
| Stop tests from waiting on asynchronous setup they do not need | [`test/trim-slow-suites`](https://github.com/michi-onl/WallpaperMotor/compare/main...test/trim-slow-suites) | Not proposed yet |
| Keep other settings usable while one is changing | [`fix/settings-locked-while-saving`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/settings-locked-while-saving) | Not proposed yet |
| feat(menu-bar): make the menu bar panel shorter and easier to read | [`feat/tidy-menu-bar-panel`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/tidy-menu-bar-panel) | Not proposed yet |
| fix(menu): open the panel over full-screen apps when the menu bar hides | [`fix/menu-bar-panel-full-screen`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/menu-bar-panel-full-screen) | Not proposed yet |
| feat(panel): list the wallpapers a smart playlist matches | [`feat/show-smart-playlist-matches`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/show-smart-playlist-matches) | Not proposed yet |
| fix(panel): name the Quick Settings hide switch like its full setting | [`fix/settings-names-and-menu-arrow`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/settings-names-and-menu-arrow) | Not proposed yet |
| Keep unchanged bridge bindings so Xcode does not recompile the app | [`fix/keep-unchanged-bindings`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/keep-unchanged-bindings) | Not proposed yet |
| build: stamp the commit without rebuilding the Rust bridge | [`fix/stamp-commit-outside-rust`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/stamp-commit-outside-rust) | Not proposed yet |
| test: run the script tests beside the Xcode build | [`test/run-script-tests-beside-the-build`](https://github.com/michi-onl/WallpaperMotor/compare/main...test/run-script-tests-beside-the-build) | Not proposed yet |
| Stop two Steam tests from failing under load | [`test/fix-flaky-steam-tests`](https://github.com/michi-onl/WallpaperMotor/compare/main...test/fix-flaky-steam-tests) | Not proposed yet |
| Translate WallpaperMotor's own strings into German | [`de/wallpapermotor-strings`](https://github.com/michi-onl/WallpaperMotor/compare/feat/tidy-menu-bar-panel...de/wallpapermotor-strings), stacked on `feat/tidy-menu-bar-panel` | Not proposed yet |
| i18n(de): add German translation draft | [`de/german-translation`](https://github.com/michi-onl/WallpaperMotor/compare/main...de/german-translation) | Not proposed yet |

These branches are not in the build:

| Change | Branch | Upstream |
|---|---|---|
| docs(design): describe the panel's design system in DESIGN.md | [`docs/design-system`](https://github.com/michi-onl/WallpaperMotor/compare/main...docs/design-system) | Not proposed yet |
| docs(readme): use plain wording and descriptive headings | [`docs/plain-readme`](https://github.com/michi-onl/WallpaperMotor/compare/main...docs/plain-readme) | Not proposed yet |
| Show the current app in the README and redraw it after each release | [`docs/readme-live-hero`](https://github.com/michi-onl/WallpaperMotor/compare/docs/shorter-readme...docs/readme-live-hero), stacked on `docs/shorter-readme` | Not proposed yet |
| docs(readme): shorten the feature table, FAQ and trust section | [`docs/shorter-readme`](https://github.com/michi-onl/WallpaperMotor/compare/docs/plain-readme...docs/shorter-readme), stacked on `docs/plain-readme` | Not proposed yet |

These changes of mine are already in upstream:

- feat(panel): show website logos on links and in the sidebar ([#470](https://github.com/MMFoundation/WallpaperMachine/pull/470))
- feat(playlists): show wallpapers moving live when dragging to reorder ([#465](https://github.com/MMFoundation/WallpaperMachine/pull/465))
- fix(panel): remove selected wallpapers and widgets with the Delete key ([#463](https://github.com/MMFoundation/WallpaperMachine/pull/463))
- feat(playlists): give playlists their own tab ([#458](https://github.com/MMFoundation/WallpaperMachine/pull/458))
- feat(panel): match push buttons and large controls to macOS ([#457](https://github.com/MMFoundation/WallpaperMachine/pull/457))
- feat(panel): show rows moving live when dragging to reorder lists ([#455](https://github.com/MMFoundation/WallpaperMachine/pull/455))
<!-- changes:end -->

`scripts/motor.py update` writes this section, so don't edit it by hand.

## How it works

- **One branch per change.** Each starts from upstream's `main`, so any of them can become a pull request there. A branch that builds on another one is marked as stacked in the table, and has to wait for that one. [motor_branches.txt](../scripts/motor_branches.txt) lists the ones that go into the build; a second table above shows the other branches on this fork.
- **Rebuilt, not maintained.** Once a day, [motor.py](../scripts/motor.py) looks for new commits on upstream's `main` or a changed branch. If there is one, it starts again from upstream's `main`, merges every branch, runs the tests and builds the app. The `wallpapermotor` branch only moves if all of that passes, and its history is replaced each time it is pushed here, so don't base work on it.
- **Conflicts are solved once.** Git remembers how I resolved a conflict and does the same in the next rebuild.
- **Its own identity.** The app has its own name and bundle ID, and upstream's update feed is removed, so an official update can't replace it. It still uses the same wallpaper library as the official app. The first install backs that library up and copies the settings over.

To build it yourself, you need the tools from upstream's [contributing guide](../CONTRIBUTING.md), and the branches above as local branches:

```sh
python3 scripts/motor.py update   # merge, test, build and push to the remote named fork
python3 scripts/motor.py install  # sign, replace the installed app and open it
```

`install` signs with an Apple Development certificate.

## Credits and license

WallpaperMachine is made by [MMFoundation](https://mmfoundation.dev/) and its contributors. This copy stays under the same license, [GPL-3.0](../LICENSE). It is not affiliated with Wallpaper Engine or Valve.
