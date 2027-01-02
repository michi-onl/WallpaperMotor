<!-- README.zh-CN.md is this page in 简体中文, README.ko.md in 한국어 and README.pt-BR.md in Português: change them together.
     The hero is six real WallpaperMachine renders on a macOS 27 desktop (menu bar and Dock drawn from
     system assets), uploaded as a GitHub attachment. When it changes, update the alt text below and the
     wallpaper credits at the end. -->
<p align="center"><sub><b>English</b>&ensp;·&ensp;<a href="README.zh-CN.md">简体中文</a>&ensp;·&ensp;<a href="README.ko.md">한국어</a>&ensp;·&ensp;<a href="README.pt-BR.md">Português</a></sub></p>

<a href="https://www.wallpapermachine.app">
  <img src="https://github.com/user-attachments/assets/df92d34d-b718-4d58-b8e9-b002c4915516" width="100%" alt="A Mac desktop cycling through six live wallpapers played by WallpaperMachine: Chisaki over rippling water, Lucy on the Moon, a Red Bull F1 car in the snow, Firefly at dusk, Ellen at a rainy bus stop and Into The Abyss, under the macOS menu bar and Dock.">
</a>

<h3 align="center">Wallpaper Engine wallpapers, now on macOS.</h3>

<p align="center">
  A free, open-source Mac app that plays Wallpaper Engine scene, video and web wallpapers<br>
  from the Steam Workshop on your desktop.
</p>

<p align="center">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest"><img src="https://img.shields.io/github/v/release/WallpaperMachine/WallpaperMachine?label=version&color=0a84ff" alt="Latest version"></a>
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/actions/workflows/version.yml"><img src="https://img.shields.io/github/actions/workflow/status/WallpaperMachine/WallpaperMachine/version.yml?branch=main&label=build" alt="Build and release status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/WallpaperMachine/WallpaperMachine?color=blue" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/macOS_15%2B-Apple_silicon-111111?logo=apple&logoColor=white" alt="macOS 15 or later on Apple silicon">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/stargazers"><img src="https://img.shields.io/github/stars/WallpaperMachine/WallpaperMachine" alt="GitHub stars"></a>
</p>

<p align="center">
  <a href="https://www.wallpapermachine.app/download"><img src="https://img.shields.io/badge/Download_for_Mac-free-0a84ff?style=for-the-badge&logo=apple&logoColor=white" height="36" alt="Download for Mac, free"></a>
  &ensp;
  <a href="https://www.wallpapermachine.app/#app"><img src="https://img.shields.io/badge/Try_it_in_your_browser-live_demo-34c759?style=for-the-badge&logo=safari&logoColor=white" height="36" alt="Try the live demo in your browser"></a>
</p>

<p align="center">
  <sub>macOS 15 Sequoia or later&ensp;·&ensp;Apple silicon (M1 or later)&ensp;·&ensp;<a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest">Release notes and checksums</a></sub>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a>&ensp;·&ensp;
  <a href="#the-app">The app</a>&ensp;·&ensp;
  <a href="#privacy-and-security">Privacy</a>&ensp;·&ensp;
  <a href="#faq">FAQ</a>&ensp;·&ensp;
  <a href="#build-from-source">Build it</a>&ensp;·&ensp;
  <a href="https://www.wallpapermachine.app/guides/">Guides</a>&ensp;·&ensp;
  <a href="docs/README.md">Documentation</a>&ensp;·&ensp;
  <a href="SPONSORS.md">Sponsor</a>
</p>

<!-- The screenshot is a GitHub attachment, hosted by issue #37 ("README app screenshot"). When it
     changes, upload the new one there and update the alt text and caption below, here, in
     README.zh-CN.md, in README.ko.md and in README.pt-BR.md. -->
<p align="center">
  <img src="https://github.com/user-attachments/assets/9526d41a-4764-4df9-a678-22d75982a7fd" width="100%" alt="WallpaperMachine’s window in the dark appearance: the Library, Steam Workshop, pixiv and Settings tabs across the top, a grid of installed wallpapers with the active one marked, the active wallpaper’s preview, compatibility check and options in the inspector on the right, and what is playing along the bottom.">
</p>

<p align="center">
  <sub>Your library in the middle, the selected wallpaper’s options on the right, what is playing along the bottom. Click Apply wallpaper to put it on your desktop.</sub>
</p>

<p align="center">
  If you like WallpaperMachine, a ⭐ helps other Mac users find it.
</p>

## Quick start

1. **Download** the [free disk image](https://www.wallpapermachine.app/download) for the latest version.
2. **Install**: open it and drag WallpaperMachine to Applications.
3. **Open** it. Apple notarized the releases after 1.8.2, so they open right away. macOS
   blocks the first launch of 1.8.2 and older until you click **Open Anyway** in
   System Settings → Privacy & Security.

With [Homebrew](https://brew.sh), one command does the first two steps:

```bash
brew install --cask wallpapermachine
```

For Nix, the [Nix guide](docs/nix.md) covers the flake package and declarative
configuration with Home Manager or nix-darwin.

On first launch, a guide helps you set up the app. The app checks for updates and asks before downloading.
The [install guide](https://www.wallpapermachine.app/guides/install/) shows each
step with pictures.

- **Without a Steam account:** the bundled video wallpaper Aurora Drift, pixiv illustrations,
  your own videos and pictures, and browsing the whole Workshop.
- **With a Steam account that owns Wallpaper Engine:** Workshop downloads, and scene
  wallpapers, which use shared resources from the Wallpaper Engine you own.

Some wallpapers may look different than in Wallpaper Engine, and Application wallpapers don't run.

To build it yourself, see [Build from source](#build-from-source).

## The app

One window with tabs across the top: your library (all wallpapers, favorites and your
collections), Steam Workshop and pixiv to browse, and Settings, with what is playing in a bar
along the bottom. You can [try a demo with a sample library in your browser](https://www.wallpapermachine.app/#app).

When you close the window, the app keeps running in the menu bar. From there you can pause,
resume, mute or go to the previous, next or a random wallpaper, on each display separately if
you have more than one. When it launches at login, it starts in the menu bar without opening
the window.

| Feature | What it does |
| --- | --- |
| [**Workshop**](docs/features/workshop-downloads.md) | Browse without signing in, download several wallpapers at once and update them in one click. |
| [**Wallpaper options**](docs/features/wallpaper-properties.md) | Change the options its artist made, preview them live and save them as presets. |
| [**Playlists**](docs/features/playlists.md) | Rotate wallpapers on a timer or at each unlock, or switch between day and night. |
| [**Displays**](docs/features/display-layouts.md) | Give each display its own wallpaper, mirror another display, or save the wallpapers of several displays as a set. |
| [**Battery and pausing**](docs/features/performance.md#playback) | Covered displays pause on their own. On battery, you can lower the quality or pause. |
| [**Desktop widgets**](docs/features/desktop-widgets.md) | Put clocks, dates, notes, countdowns and more on top of any wallpaper. |
| [**Automation**](docs/features/automation.md) | Change wallpapers by time, sunrise and sunset, appearance or Focus, or control them from Shortcuts and Siri. |
| [**Your own files**](docs/features/control-panel.md#downloads-and-import) | Import videos, pictures and Wallpaper Engine folders, or [link a folder](docs/features/linked-folders.md) so that new files in it show up in the library. |

The app can also save [pixiv](docs/features/pixiv.md) illustrations as wallpapers, make wallpapers [react to music](docs/features/audio-response.md)
and [back up your setup](docs/features/backup-restore.md). The animated [lock screen and screen saver](docs/features/lock-screen.md) are experimental.
The app is available in English, [简体中文, 繁體中文, 日本語, 한국어 and Português](docs/features/control-panel.md#language).
The [documentation](docs/README.md) covers every feature.

## Privacy and security

- **Privacy.** The app connects to Steam for the Workshop, to pixiv when you open
  it, and to our website (or GitHub) for update checks. It also sends a
  [daily count](docs/features/telemetry.md#daily-active-count) that it ran that day, with
  its version and no install ID, so we know how many Macs use it. If you turn on
  [Send performance data](docs/features/telemetry.md), it sends one small report a day
  with load times, frame rates, memory and energy use, and whether the app crashed. The
  report also holds the Workshop IDs of wallpapers you used, your Mac's model, hardware
  and macOS version, and a random install ID. It has no names, files or
  account details, and turning it off deletes what was sent. Sign-ins and passwords stay
  on your Mac.
- **Signed updates.** Sparkle checks WallpaperMachine’s signed feed and verifies the
  archive before extraction. Updates come through our website with GitHub as a backup;
  [you choose when to download and restart](docs/features/updates.md).
- **Verifiable builds.** [GitHub Actions](docs/release.md#build-buildyml) builds and tests
  every release from a tagged commit, then publishes it with a SHA-256 checksum and a
  build provenance attestation. To check that a download came from this repository's
  workflow:
  ```sh
  gh attestation verify WallpaperMachine-*-arm64.dmg --repo WallpaperMachine/WallpaperMachine
  ```

## Architecture

| Layer | What it does |
| --- | --- |
| **Swift shell** | The AppKit app. Its control panel is native SwiftUI ([`App/Views/ControlPanel`](App/Views/ControlPanel)), and [web wallpapers](docs/features/web-wallpapers.md) run in web views of their own. |
| **Rust core** | The renderer ([`Renderer/`](Renderer)): displays, wallpaper windows, video decode and audio capture, bridged to Swift with uniffi. |
| **C++ scene engine** | The project's scene engine ([`Renderer/Engine`](Renderer/Engine)), statically linked into the Rust core, draws scene wallpapers. |
| **Metal** | Scenes render natively on Metal. If the native renderer cannot draw a scene, the scene keeps its last picture and the app says why in [Settings → Performance](docs/features/performance.md). Video wallpapers play with the app's own players (AVFoundation, and a WebM player for WebM and Matroska files). |
| **Lock screen** | A sandboxed ExtensionKit extension ([`Extension/`](Extension)). |

How the parts communicate: [docs/architecture.md](docs/architecture.md).
Where each file lives: [docs/repository-layout.md](docs/repository-layout.md).

## FAQ

<details>
<summary><b>Do I need to own Wallpaper Engine?</b></summary>

You can browse the Workshop without signing in. Workshop downloads require a
Steam account that owns Wallpaper Engine, and scene wallpapers need shared
resources from a purchased Wallpaper Engine installation. The bundled video
wallpaper, Aurora Drift, plays without either. More in
[Workshop browsing and downloads](docs/features/workshop-downloads.md).

</details>

<details>
<summary><b>Which Macs is it built for?</b></summary>

Macs with Apple silicon (M1 or later) running macOS 15 Sequoia or later. The
animated lock screen needs macOS 26 Tahoe or later. Intel Macs aren't supported.

</details>

<details>
<summary><b>Will every wallpaper work?</b></summary>

No. WallpaperMachine plays scene, video and web wallpapers, but some Workshop
items may not look the same as in Wallpaper Engine, and Application wallpapers
don't run. If one looks wrong,
**Not working? Report on GitHub** in its details opens a new
[GitHub issue](https://github.com/WallpaperMachine/WallpaperMachine/issues) with
that wallpaper's information filled in, for you to check and send. To attach
logs, export a [diagnostics report](docs/features/diagnostics.md) from
Settings → Storage → Troubleshooting. Home folder paths, your Mac user name and
Steam account names are replaced first.

</details>

<details>
<summary><b>Does it use my proxy?</b></summary>

Yes, the macOS system proxy: browsing, previews and SteamCMD downloads all follow
System Settings → Network → Details → Proxies, so there is no separate setting.
A proxy app in rule mode still decides by host name, so if Steam downloads fail
outside global mode, route `steamserver.net`, `steamcontent.com`,
`steamcommunity.com` and `steampowered.com` through the proxy
([details](docs/features/workshop-downloads.md#proxies)).

</details>

## Build from source

WallpaperMachine builds on a Mac with Apple silicon, Xcode 26 (macOS 15.6 or later), a
full Xcode selected with `xcode-select` and the Homebrew packages listed under
[Prerequisites](docs/build.md#prerequisites). The renderer and scene engine are in
[`Renderer/`](Renderer). Third-party code is vendored under [`ThirdParty/`](ThirdParty),
so there are no submodules to fetch.

```sh
python3 scripts/build.py --configuration Release   # renderer, bindings, Xcode project, app
```

The app lands in `build/Build/Products/Release/WallpaperMachine.app`.
`python3 scripts/test.py` runs the tests, and
`python3 scripts/package.py --configuration Release --install` makes the bundle
self-contained, wraps it in a disk image and copies it to `~/Applications`.
Scene wallpapers also need shared resources from a Wallpaper Engine you own.

Toolchain, packaging and troubleshooting: [docs/build.md](docs/build.md).
Working on the code: [CONTRIBUTING.md](CONTRIBUTING.md).
Translating the app, or asking for another language: [Crowdin](https://translate.wallpapermachine.app/project/wallpaper-machine),
no code needed ([how it reaches the app](docs/localization.md#contributing-translations)).

## Documentation

[docs/README.md](docs/README.md) lists every document, and the [changelog](CHANGELOG.md) covers each version.

Ask questions in [Discussions](https://github.com/WallpaperMachine/WallpaperMachine/discussions/categories/q-a)
or on MMFoundation's [Discord](https://mmfoundation.dev/discord), and suggest ideas with a [feature request](https://github.com/WallpaperMachine/WallpaperMachine/issues/new?template=feature_request.yml).
Report security problems privately, as [SECURITY.md](SECURITY.md) explains.

## Also from MMFoundation

<!-- MMFoundation's other Mac app. The icon is the one on MMFoundation's GitHub profile
     (MMFoundation/.github, profile/assets) and the sentence follows OhMyShot's README and
     repository description: change them together. README.md, README.zh-CN.md, README.ko.md and
     README.pt-BR.md carry the same block; the website link goes to its Chinese pages from Chinese. -->
<p align="center">
  <a href="https://www.ohmyshot.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-dark.png">
      <img src="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-light.png" width="72" height="72" alt="OhMyShot app icon">
    </picture>
  </a>
</p>

<h3 align="center"><a href="https://www.ohmyshot.org">OhMyShot</a></h3>

<p align="center">
  A native macOS capture tool from the people who make WallpaperMachine: screenshots, recordings,
  annotation, pins and on-device OCR, built to cost nothing while it waits in the menu bar.
  Free and open source, like WallpaperMachine.
</p>

<p align="center">
  <a href="https://github.com/MMFoundation/OhMyShot/releases/latest"><img src="https://img.shields.io/badge/Download_OhMyShot-free-3D7FEA?style=for-the-badge&logo=apple&logoColor=white" height="28" alt="Download OhMyShot, free"></a>
</p>

<p align="center">
  <sub>macOS 26 Tahoe or later&ensp;·&ensp;Apple silicon&ensp;·&ensp;<a href="https://www.ohmyshot.org">Website</a>&ensp;·&ensp;<a href="https://github.com/MMFoundation/OhMyShot">Source on GitHub</a></sub>
</p>

## Sponsors

WallpaperMachine is a project of [MMFoundation](https://mmfoundation.dev/), which takes
sponsorship on [Open Collective](https://opencollective.com/mmfoundation). Every
contribution and expense is public there. Sponsors appear here: a company with its logo
and a link, a person with their avatar. Sponsoring does not unlock any features. [SPONSORS.md](SPONSORS.md) explains how to give.

<!-- MMFoundation's sponsors, drawn by Open Collective and kept current there (its images are
     cached for up to a day): each company's logo links to its website, and people's avatars to the
     Collective. While no company sponsors, the first logo slot is Open Collective's Contribute button.
     The slots run from the middle out (8 6 4 2 0 1 3 5 7 9), so the first sponsor stands in the
     middle and the row stays centred while slots are empty.
     The same block is in OhMyShot's README. -->
<p align="center">
  <a href="https://opencollective.com/mmfoundation/organization/8/website"><img src="https://opencollective.com/mmfoundation/organization/8/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/6/website"><img src="https://opencollective.com/mmfoundation/organization/6/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/4/website"><img src="https://opencollective.com/mmfoundation/organization/4/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/2/website"><img src="https://opencollective.com/mmfoundation/organization/2/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/0/website"><img src="https://opencollective.com/mmfoundation/organization/0/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/1/website"><img src="https://opencollective.com/mmfoundation/organization/1/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/3/website"><img src="https://opencollective.com/mmfoundation/organization/3/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/5/website"><img src="https://opencollective.com/mmfoundation/organization/5/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/7/website"><img src="https://opencollective.com/mmfoundation/organization/7/avatar.svg" alt="Sponsor"></a>
  <a href="https://opencollective.com/mmfoundation/organization/9/website"><img src="https://opencollective.com/mmfoundation/organization/9/avatar.svg" alt="Sponsor"></a>
</p>
<p align="center">
  <a href="https://opencollective.com/mmfoundation"><img src="https://opencollective.com/mmfoundation/individuals.svg?width=890&avatarHeight=48&button=false" alt="People who sponsor MMFoundation on Open Collective"></a>
</p>

## Priority Support members

Thank you to every Priority Support member. Those who choose to be shown are listed here and on the
[thank-you wall](https://www.wallpapermachine.app/#sponsors). The listing is off by
default for new buyers and isn't part of what they buy. Members who bought Priority
Support under its earlier name, Supporter, keep the place they were promised.

[Priority Support](https://www.wallpapermachine.app/pricing/) is a paid service
that answers your questions first; the app and its source stay free for everyone.
To sponsor the project, see [SPONSORS.md](SPONSORS.md).

<!-- supporters:start: written by scripts/update_sponsors.py from the website's thank-you wall; edits here are overwritten -->
<p align="center">
  <a href="https://www.wallpapermachine.app/#sponsors"><img src="https://www.wallpapermachine.app/sponsors/wall?v=436940e943a0" width="100%" alt="WallpaperMachine Priority Support members: xwei12, umitsurumi, ReinforceZwei, hahagei2580, 你识认我, Yanami, LettuceWeng, Slikk878, 我懶得想, ZhuLegend, Muchacho Lindo, pardo, backtosq1, 牛牛. 14 Priority Support members on the wall. 9 more stay private."></a>
</p>
<!-- supporters:end -->

## License

The source is offered under the GNU General Public License, version 3 only
([LICENSE](LICENSE)). Vendored third-party code keeps its own copyright and license notices,
recorded in [ThirdParty/provenance.json](ThirdParty/provenance.json). Every recipient
keeps every right the GPL grants, whether or not they buy Priority Support.

[LICENSING.md](LICENSING.md) explains where the code comes from, the license of
each third-party component, Priority Support, and where the source of each download is. The
Apache-2.0 and GPL-3.0 components the build used to link (MoltenVK, the Vulkan loader,
SPIRV-Tools, glslang, the vendored spirv_reflect, and the spirv Rust crate) were removed
on 2026-10-17 under the earlier GPL-2.0-only policy and are GPLv3-compatible. Workshop
wallpapers belong to their creators, and scene resources come from a Wallpaper
Engine you own; the app bundles neither.

## Friend Link

- [linux.do](https://linux.do): Where possible begins

## Star History

<a href="https://www.star-history.com/?repos=wallpapermachine%2Fwallpapermachine&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
 </picture>
</a>

<br>

<p align="center">
  <img src="App/Resources/Assets.xcassets/AppIconDay.imageset/day.png" width="72" alt="WallpaperMachine app icon">
</p>

<p align="center">
  <sub>
    A project of <a href="https://mmfoundation.dev/">MMFoundation</a>. Not affiliated with Wallpaper Engine or Valve.<br>
    Wallpapers shown: <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3632513108">千咲 · 不散的春之花</a> and <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3276911872">流萤 · 仲夏萤火之约</a> by 夜莺Night, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3521337568">Cyberpunk: Edgerunner-Lucy</a> by 凉粥, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3648679058">RedBull F1 2026</a> by a bad driver, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3288938880">绝区零 · 艾莲乔</a> by BIGDEECK and <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3626305963">Into The Abyss</a> by Blloopy. All artwork rights remain with their owners.
  </sub>
</p>
