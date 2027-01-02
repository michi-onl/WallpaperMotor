# WallpaperMotor

This is my development copy of [WallpaperMachine](https://github.com/MMFoundation/WallpaperMachine), the free Mac app that plays Wallpaper Engine wallpapers, with all my changes applied. I use it every day on my own Mac.

If you just want the app, get it from [upstream](https://github.com/MMFoundation/WallpaperMachine/releases/latest). I don't publish downloads here or offer support. [Upstream's README](../README.md) explains what the app does.

## What differs from upstream

<!-- changes:start -->
Based on upstream [v1.26.0](https://github.com/MMFoundation/WallpaperMachine/releases/tag/v1.26.0).

| Change | Branch | Upstream |
|---|---|---|
| Own name, bundle IDs and build script, without upstream's update feed | [`wallpapermotor-base`](https://github.com/michi-onl/WallpaperMotor/compare/main...wallpapermotor-base) | Stays here |
| Keep layout and preset IDs when a sync pull replaces them | [`fix/keep-ids-on-sync`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/keep-ids-on-sync) | Not proposed yet |
| Keep the wallpaper on screen across a restart | [`fix/keep-wallpaper-across-restart`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/keep-wallpaper-across-restart) | Not proposed yet |
| Remove unreachable code | [`refactor/remove-dead-code`](https://github.com/michi-onl/WallpaperMotor/compare/main...refactor/remove-dead-code) | Not proposed yet |
| Subscribe to the selected wallpapers on Steam | [`feat/bulk-subscribe`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/bulk-subscribe) | Not proposed yet |
| Remove selected wallpapers and widgets with the Delete key | [`delete-key`](https://github.com/michi-onl/WallpaperMotor/compare/main...delete-key) | [#463](https://github.com/MMFoundation/WallpaperMachine/pull/463), merged after v1.26.0 |
| Show wallpapers moving live when dragging to reorder | [`playlists-live-reorder`](https://github.com/michi-onl/WallpaperMotor/compare/main...playlists-live-reorder) | [#465](https://github.com/MMFoundation/WallpaperMachine/pull/465), merged after v1.26.0 |
| Sort wallpapers into playlists by mood and for work | [`feat/mood-playlists`](https://github.com/michi-onl/WallpaperMotor/compare/main...feat/mood-playlists) | Not proposed yet |
| Show the current wallpaper on a mirror that is plugged back in | [`fix/stale-mirror-on-replug`](https://github.com/michi-onl/WallpaperMotor/compare/main...fix/stale-mirror-on-replug) | Not proposed yet |
| Stop tests from waiting on asynchronous setup they do not need | [`test/trim-slow-suites`](https://github.com/michi-onl/WallpaperMotor/compare/main...test/trim-slow-suites) | Not proposed yet |

These changes of mine are already in upstream:

- feat(panel): show website logos on links and in the sidebar ([#470](https://github.com/MMFoundation/WallpaperMachine/pull/470))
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
