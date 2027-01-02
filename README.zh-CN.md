<!-- README.md in 简体中文: change both together. Wording follows the app's zh-Hans catalog
     (App/Resources/Localizable.xcstrings) and the website's /zh/ pages. The Supporter list between the markers is written by scripts/update_sponsors.py, as in README.md. -->
<p align="center"><sub><a href="README.md">English</a>&ensp;·&ensp;<b>简体中文</b>&ensp;·&ensp;<a href="README.ko.md">한국어</a>&ensp;·&ensp;<a href="README.pt-BR.md">Português</a></sub></p>

<a href="https://www.wallpapermachine.app/zh/">
  <img src="https://github.com/user-attachments/assets/df92d34d-b718-4d58-b8e9-b002c4915516" width="100%" alt="一台 Mac 的桌面轮流播放 WallpaperMachine 的六张动态壁纸：水波中的千咲、月球上的 Lucy、雪地里的红牛 F1 赛车、黄昏中的流萤、雨中公交站的艾莲，以及 Into The Abyss，上方是 macOS 菜单栏，下方是程序坞。">
</a>

<h3 align="center">Wallpaper Engine 壁纸，现已来到 macOS。</h3>

<p align="center">
  一款免费、开源的 Mac 应用，直接从 Steam 创意工坊获取 Wallpaper Engine 的<br>场景、视频和网页壁纸，在你的桌面上播放。
</p>

<p align="center">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest"><img src="https://img.shields.io/github/v/release/WallpaperMachine/WallpaperMachine?label=version&color=0a84ff" alt="最新版本"></a>
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/actions/workflows/version.yml"><img src="https://img.shields.io/github/actions/workflow/status/WallpaperMachine/WallpaperMachine/version.yml?branch=main&label=build" alt="构建与发布状态"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/WallpaperMachine/WallpaperMachine?color=blue" alt="许可证：GPL-3.0"></a>
  <img src="https://img.shields.io/badge/macOS_15%2B-Apple_silicon-111111?logo=apple&logoColor=white" alt="macOS 15 或更高版本，Apple 芯片">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/stargazers"><img src="https://img.shields.io/github/stars/WallpaperMachine/WallpaperMachine" alt="GitHub 星标"></a>
</p>

<p align="center">
  <a href="https://www.wallpapermachine.app/download"><img src="https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD_Mac_%E7%89%88-%E5%85%8D%E8%B4%B9-0a84ff?style=for-the-badge&logo=apple&logoColor=white" height="36" alt="免费下载 Mac 版"></a>
  &ensp;
  <a href="https://www.wallpapermachine.app/zh/#app"><img src="https://img.shields.io/badge/%E5%9C%A8%E6%B5%8F%E8%A7%88%E5%99%A8%E4%B8%AD%E8%AF%95%E7%94%A8-%E5%9C%A8%E7%BA%BF%E6%BC%94%E7%A4%BA-34c759?style=for-the-badge&logo=safari&logoColor=white" height="36" alt="在浏览器中试用在线演示"></a>
</p>

<p align="center">
  <sub>macOS 15 Sequoia 或更高版本&ensp;·&ensp;Apple 芯片（M1 或更新机型）&ensp;·&ensp;<a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest">发布说明与校验和</a></sub>
</p>

<p align="center">
  <a href="#快速开始">快速开始</a>&ensp;·&ensp;
  <a href="#应用一览">应用一览</a>&ensp;·&ensp;
  <a href="#隐私与安全">隐私与安全</a>&ensp;·&ensp;
  <a href="#常见问题">常见问题</a>&ensp;·&ensp;
  <a href="#开源与自行构建">自行构建</a>&ensp;·&ensp;
  <a href="https://www.wallpapermachine.app/zh/guides/">使用指南</a>&ensp;·&ensp;
  <a href="docs/README.md">文档（英文）</a>&ensp;·&ensp;
  <a href="SPONSORS.md">赞助</a>
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/9526d41a-4764-4df9-a678-22d75982a7fd" width="100%" alt="深色外观下的 WallpaperMachine 窗口：顶部是“壁纸库”“Steam 创意工坊”“pixiv”和“设置”标签页，中间是已安装壁纸的网格并标出了正在播放的那张，右侧检查器显示它的预览、兼容性检查和选项，底部是正在播放的内容。">
</p>

<p align="center">
  <sub>中间是你的壁纸库，右侧是所选壁纸的选项，底部是正在播放的内容。点按“应用壁纸”，即可把它设为桌面。</sub>
</p>

<p align="center">
  如果你喜欢 WallpaperMachine，点一颗 ⭐ 能帮更多 Mac 用户找到它。
</p>

## 快速开始

1. **下载**最新版本的[免费磁盘映像](https://www.wallpapermachine.app/download)。
2. **安装**：打开它，把 WallpaperMachine 拖到“应用程序”文件夹。
3. **打开**它。1.8.2 之后的版本已通过 Apple 公证，可以直接打开；1.8.2 及更早的版本未经公证，macOS 会拦下首次启动：在“系统设置 → 隐私与安全性”中点按一次**仍要打开**即可。

使用 [Homebrew](https://brew.sh) 时，一条命令就能完成前两步：

```bash
brew install --cask wallpapermachine
```

使用 Nix 时，[Nix 指南](docs/nix.md)介绍了 flake 软件包，以及通过 Home Manager 或
nix-darwin 声明式配置应用的方法。

首次启动时，引导会带你完成设置。应用会自动检查更新，下载前会先询问你。[安装指南](https://www.wallpapermachine.app/zh/guides/install/)配有图片，逐步介绍每一个步骤。

- **没有 Steam 账户：** 可以使用内置视频壁纸 Aurora Drift、pixiv 插画、你自己的视频和图片，并浏览整个创意工坊。
- **使用拥有 Wallpaper Engine 的 Steam 账户：** 从创意工坊下载，以及播放场景壁纸；场景壁纸需要用到你所拥有的 Wallpaper Engine 中的共享资源。

部分壁纸的显示效果可能与 Wallpaper Engine 中不同，应用程序（Application）类壁纸无法运行。

想自己构建，见[开源与自行构建](#开源与自行构建)。

## 应用一览

一个顶部带标签页的窗口：你的壁纸库（全部壁纸、收藏和你的合集）、浏览 Steam 创意工坊和 pixiv，以及设置；正在播放的壁纸显示在窗口底部的栏中。你可以[在浏览器中试用带示例壁纸库的演示](https://www.wallpapermachine.app/zh/#app)。

关闭窗口后，应用会继续在菜单栏中运行，你可以在那里暂停、恢复、静音，或切换到上一张、下一张或随机一张壁纸；有多台显示器时，每台显示器都可以单独操作。登录时自动启动的话，应用会直接在菜单栏中运行，不打开窗口。

| 功能 | 作用 |
| --- | --- |
| [**创意工坊**](docs/features/workshop-downloads.md) | 无需登录即可浏览，可同时下载多张壁纸，并一键更新。 |
| [**壁纸选项**](docs/features/wallpaper-properties.md) | 调整作者提供的选项，实时预览效果，并保存为预设。 |
| [**播放列表**](docs/features/playlists.md) | 按时间间隔或在每次解锁时更换壁纸，也可以在白天和夜晚的壁纸之间切换。 |
| [**显示器**](docs/features/display-layouts.md) | 为每台显示器设置不同的壁纸、镜像另一台显示器，或把多台显示器的壁纸保存为一套方案。 |
| [**电池与暂停**](docs/features/performance.md#playback) | 显示器被遮住时，它的壁纸会自动暂停。使用电池时，可以降低画质或暂停。 |
| [**桌面小组件**](docs/features/desktop-widgets.md) | 在任何壁纸上方显示时钟、日期、便签、倒数日等。 |
| [**自动化**](docs/features/automation.md) | 按时间、日出日落、外观或专注模式更换壁纸，也可以用“快捷指令”和 Siri 控制。 |
| [**你自己的文件**](docs/features/control-panel.md#downloads-and-import) | 导入视频、图片和 Wallpaper Engine 文件夹，或[关联文件夹](docs/features/linked-folders.md)，让其中的新文件自动出现在壁纸库中。 |

应用还可以把 [pixiv](docs/features/pixiv.md) 插画保存为壁纸、让壁纸[随音乐变化](docs/features/audio-response.md)，并[备份你的设置](docs/features/backup-restore.md)。动态[锁定屏幕和屏幕保护程序](docs/features/lock-screen.md)是实验性功能。界面提供 [English、简体中文、繁體中文、日本語、한국어和 Português](docs/features/control-panel.md#language)。全部功能见[文档](docs/README.md)（英文）。

## 隐私与安全

- **隐私。** 应用会连接 Steam 以使用创意工坊，在你打开 pixiv 时连接 pixiv，并连接官网（或 GitHub）检查更新。应用每天还会发送一次[使用计数](docs/features/telemetry.md#daily-active-count)，只说明它当天运行过，带有版本号，不带安装 ID，用来统计有多少台 Mac 在用。如果你打开[发送性能数据](docs/features/telemetry.md)，应用每天会发送一份小报告，内容包括加载耗时、帧率、内存和能耗情况，以及应用是否崩溃过。报告还包含你用过的壁纸的创意工坊 ID、你的 Mac 型号、硬件信息和 macOS 版本，以及一个随机安装 ID。报告不包含名称、文件或账户信息，关闭后会删除已发送的数据。登录信息和密码保存在你的 Mac 上。
- **签名更新。** Sparkle 会验证 WallpaperMachine 的更新列表，并在解压前验证安装包的签名。更新优先从官网下载，GitHub 是备用源；[何时下载、何时重启由你决定](docs/features/updates.md)。
- **可验证的构建。** 每个版本都由 [GitHub Actions](docs/release.md#build-buildyml) 从打了标签的提交构建并测试，然后附带 SHA-256 校验和与构建来源证明（build provenance attestation）发布。验证下载的文件确实来自本仓库的工作流：
  ```sh
  gh attestation verify WallpaperMachine-*-arm64.dmg --repo WallpaperMachine/WallpaperMachine
  ```

## 架构

| 层 | 作用 |
| --- | --- |
| **Swift 外壳** | AppKit 应用。控制面板是原生 SwiftUI 界面（[`App/Views/ControlPanel`](App/Views/ControlPanel)），[网页壁纸](docs/features/web-wallpapers.md)在各自的 web view 中运行。 |
| **Rust 核心** | 渲染器（[`Renderer/`](Renderer)）：负责显示器、壁纸窗口、视频解码和音频捕获，通过 uniffi 桥接到 Swift。 |
| **C++ 场景引擎** | 本项目的场景引擎（[`Renderer/Engine`](Renderer/Engine)），静态链接进 Rust 核心，负责绘制场景壁纸。 |
| **Metal** | 场景直接用原生 Metal 渲染，如果原生渲染器无法绘制某个场景，该场景会保留最后一帧画面，原因显示在[设置 → 性能](docs/features/performance.md)中。视频壁纸由应用自带的播放器播放（AVFoundation，WebM 和 Matroska 文件使用自带的 WebM 播放器）。 |
| **锁定屏幕** | 一个沙盒化的 ExtensionKit 扩展（[`Extension/`](Extension)）。 |

各部分如何协作：[docs/architecture.md](docs/architecture.md)。每个文件放在哪里：[docs/repository-layout.md](docs/repository-layout.md)。

## 常见问题

<details>
<summary><b>需要购买 Wallpaper Engine 吗？</b></summary>

无需登录即可浏览创意工坊。从创意工坊下载需要一个拥有 Wallpaper Engine 的 Steam 账户，场景壁纸还需要已购买的 Wallpaper Engine 安装中的共享资源。内置的视频壁纸 Aurora Drift 两者都不需要。下载如何进行，见[在 Mac 上使用 Steam 创意工坊](https://www.wallpapermachine.app/zh/guides/steam-workshop-on-mac/)。

</details>

<details>
<summary><b>适用于哪些 Mac？</b></summary>

WallpaperMachine 为搭载 Apple 芯片（M1 或更新机型）、运行 macOS 15 Sequoia 或更高版本的 Mac 打造；动态锁屏需要 macOS 26 Tahoe 或更高版本。不支持 Intel 芯片的 Mac。

</details>

<details>
<summary><b>所有壁纸都能用吗？</b></summary>

不是。WallpaperMachine 可以播放场景、视频和网页壁纸，但部分创意工坊项目的显示效果可能与 Wallpaper Engine 中不同，应用程序（Application）类壁纸无法运行。如果某张壁纸显示不对，在它的详情中点按**无法正常使用？在 GitHub 上反馈**，会打开一个填好该壁纸信息的新 [GitHub issue](https://github.com/WallpaperMachine/WallpaperMachine/issues)，供你检查后提交。如需附上日志，请在“设置 → 存储 → 故障排查”中导出[诊断报告](docs/features/diagnostics.md)，其中的个人文件夹路径、Mac 用户名和 Steam 账户名会先被替换掉。

</details>

<details>
<summary><b>会使用我的代理吗？</b></summary>

会，使用的是 macOS 系统代理：浏览、预览图和 SteamCMD 下载都遵循“系统设置 → 网络 → 详细信息 → 代理”，因此没有单独的设置。规则模式下的代理软件仍按域名分流；如果只有全局模式下 Steam 下载才正常，请把 `steamserver.net`、`steamcontent.com`、`steamcommunity.com` 和 `steampowered.com` 设为走代理（[详细说明](docs/features/workshop-downloads.md#proxies)）。

</details>

## 开源与自行构建

构建需要搭载 Apple 芯片的 Mac、Xcode 26（macOS 15.6 或更高版本）、用 `xcode-select` 选定的完整 Xcode，以及[先决条件](docs/build.md#prerequisites)中列出的 Homebrew 软件包。渲染器和场景引擎位于 [`Renderer/`](Renderer)。第三方代码内置在 [`ThirdParty/`](ThirdParty) 中，无需拉取子模块。

```sh
python3 scripts/build.py --configuration Release   # 渲染器、绑定、Xcode 项目和应用
```

构建好的应用位于 `build/Build/Products/Release/WallpaperMachine.app`。`python3 scripts/test.py` 运行测试，`python3 scripts/package.py --configuration Release --install` 会让应用包自包含、封装成磁盘映像，并复制到 `~/Applications`。场景壁纸同样需要你所拥有的 Wallpaper Engine 中的共享资源。

工具链、打包和故障排查：[docs/build.md](docs/build.md)。参与开发：[CONTRIBUTING.md](CONTRIBUTING.md)。
翻译应用或申请新的语言：在 [Crowdin](https://translate.wallpapermachine.app/project/wallpaper-machine) 上进行，不需要写代码（[译文如何进入应用](docs/localization.md#contributing-translations)）。

## 文档

[docs/README.md](docs/README.md)（英文）列出了全部文档，[更新日志](CHANGELOG.md)记录了每个版本的变更，含简体中文。

问题请发到 [Discussions](https://github.com/WallpaperMachine/WallpaperMachine/discussions/categories/q-a) 或 MMFoundation 的 [Discord](https://mmfoundation.dev/discord)，想法请提交[功能建议](https://github.com/WallpaperMachine/WallpaperMachine/issues/new?template=feature_request.yml)，中文即可。安全问题请私下报告，见 [SECURITY.md](SECURITY.md)（英文）。

## MMFoundation 的另一款应用

<!-- MMFoundation's other Mac app. The icon is the one on MMFoundation's GitHub profile
     (MMFoundation/.github, profile/assets) and the sentence follows OhMyShot's README and
     repository description: change them together. README.md, README.zh-CN.md, README.ko.md and
     README.pt-BR.md carry the same block; the website link goes to its Chinese pages from Chinese. -->
<p align="center">
  <a href="https://www.ohmyshot.org/zh/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-dark.png">
      <img src="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-light.png" width="72" height="72" alt="OhMyShot 应用图标">
    </picture>
  </a>
</p>

<h3 align="center"><a href="https://www.ohmyshot.org/zh/">OhMyShot</a></h3>

<p align="center">
  WallpaperMachine 团队做的原生 macOS 截图工具：截图、录屏、标注、贴图和端侧 OCR，常驻菜单栏时几乎不耗电。和 WallpaperMachine 一样免费、开源。
</p>

<p align="center">
  <a href="https://github.com/MMFoundation/OhMyShot/releases/latest"><img src="https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD_OhMyShot-%E5%85%8D%E8%B4%B9-3D7FEA?style=for-the-badge&logo=apple&logoColor=white" height="28" alt="免费下载 OhMyShot"></a>
</p>

<p align="center">
  <sub>macOS 26 Tahoe 或更高版本&ensp;·&ensp;Apple 芯片&ensp;·&ensp;<a href="https://www.ohmyshot.org/zh/">官网</a>&ensp;·&ensp;<a href="https://github.com/MMFoundation/OhMyShot">GitHub 源代码</a></sub>
</p>

## Open Collective 赞助者

WallpaperMachine 是 [MMFoundation](https://mmfoundation.dev/zh/) 的项目。MMFoundation 在 [Open Collective](https://opencollective.com/mmfoundation) 上接受赞助，每一笔赞助和每一笔开销都在那里公开。赞助者会出现在这里：公司展示标志和链接，个人展示头像。赞助不会解锁任何功能。如何赞助见 [SPONSORS.md](SPONSORS.md)（英文）。

<!-- MMFoundation's sponsors, drawn by Open Collective and kept current there (its images are
     cached for up to a day): each company's logo links to its website, and people's avatars to the
     Collective. While no company sponsors, the first logo slot is Open Collective's Contribute button.
     The slots run from the middle out (8 6 4 2 0 1 3 5 7 9), so the first sponsor stands in the
     middle and the row stays centred while slots are empty.
     The same block is in OhMyShot's README. -->
<p align="center">
  <a href="https://opencollective.com/mmfoundation/organization/8/website"><img src="https://opencollective.com/mmfoundation/organization/8/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/6/website"><img src="https://opencollective.com/mmfoundation/organization/6/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/4/website"><img src="https://opencollective.com/mmfoundation/organization/4/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/2/website"><img src="https://opencollective.com/mmfoundation/organization/2/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/0/website"><img src="https://opencollective.com/mmfoundation/organization/0/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/1/website"><img src="https://opencollective.com/mmfoundation/organization/1/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/3/website"><img src="https://opencollective.com/mmfoundation/organization/3/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/5/website"><img src="https://opencollective.com/mmfoundation/organization/5/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/7/website"><img src="https://opencollective.com/mmfoundation/organization/7/avatar.svg" alt="赞助者"></a>
  <a href="https://opencollective.com/mmfoundation/organization/9/website"><img src="https://opencollective.com/mmfoundation/organization/9/avatar.svg" alt="赞助者"></a>
</p>
<p align="center">
  <a href="https://opencollective.com/mmfoundation"><img src="https://opencollective.com/mmfoundation/individuals.svg?width=890&avatarHeight=48&button=false" alt="在 Open Collective 上赞助 MMFoundation 的个人"></a>
</p>

## 致每一位优先支持用户

选择公开展示的优先支持用户会列在这里和[致谢墙](https://www.wallpapermachine.app/zh/#sponsors)上。以“支持者”名义购买的用户，保留当时承诺给他们的位置。新购买者可以选择出现在致谢墙上；默认关闭，不算在购买内容里。[优先支持](https://www.wallpapermachine.app/zh/pricing/)是一项付费服务，你的问题会优先得到回复；应用及其源代码对所有人始终免费。从中国 IP 访问网站时，结账可以使用支付宝和微信支付；如果正在使用 VPN 或代理，请先关闭。想赞助这个项目，请看 [SPONSORS.md](SPONSORS.md)（英文）。

<!-- supporters:start: written by scripts/update_sponsors.py from the website's thank-you wall; edits here are overwritten -->
<p align="center">
  <a href="https://www.wallpapermachine.app/#sponsors"><img src="https://www.wallpapermachine.app/sponsors/wall?v=436940e943a0" width="100%" alt="WallpaperMachine Priority Support members: xwei12, umitsurumi, ReinforceZwei, hahagei2580, 你识认我, Yanami, LettuceWeng, Slikk878, 我懶得想, ZhuLegend, Muchacho Lindo, pardo, backtosq1, 牛牛. 14 Priority Support members on the wall. 9 more stay private."></a>
</p>
<!-- supporters:end -->

## 许可证

本节为译文，如有出入，以英文 [README](README.md#license) 和 [LICENSE](LICENSE) 为准。

源代码以 GNU 通用公共许可证第 3 版（仅限该版本）提供（[LICENSE](LICENSE)）。内置的第三方代码保留其各自的版权和许可声明，记录在 [ThirdParty/provenance.json](ThirdParty/provenance.json) 中。无论是否购买优先支持，每位接收者都享有 GPL 授予的全部权利。

[LICENSING.md](LICENSING.md) 说明了代码的来源、每个第三方组件的许可证、优先支持，以及每个下载对应的源代码在哪里。构建过去所链接的 Apache-2.0 与 GPL-3.0 组件（MoltenVK、Vulkan loader、SPIRV-Tools、glslang、内置的 spirv_reflect，以及 spirv Rust crate）已于 2026-10-17 在早先的 GPL-2.0-only 政策下移除，这些组件与 GPLv3 兼容。创意工坊壁纸归其创作者所有，场景资源来自你所拥有的 Wallpaper Engine；应用两者都不附带。

## 友情链接

- [linux.do](https://linux.do)：一切可能，从这里开始

## Star 历史

<a href="https://www.star-history.com/?repos=wallpapermachine%2Fwallpapermachine&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
 </picture>
</a>

<br>

<p align="center">
  <img src="App/Resources/Assets.xcassets/AppIconDay.imageset/day.png" width="72" alt="WallpaperMachine 应用图标">
</p>

<p align="center">
  <sub>
    <a href="https://mmfoundation.dev/zh/">MMFoundation</a> 的项目，与 Wallpaper Engine 及 Valve 均无关联。<br>图中壁纸：夜莺Night 的 <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3632513108">千咲 · 不散的春之花</a>和<a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3276911872">流萤 · 仲夏萤火之约</a>，凉粥的 <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3521337568">Cyberpunk: Edgerunner-Lucy</a>，a bad driver 的 <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3648679058">RedBull F1 2026</a>，BIGDEECK 的 <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3288938880">绝区零 · 艾莲乔</a>，以及 Blloopy 的 <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3626305963">Into The Abyss</a>。所有作品的版权归其所有者。
  </sub>
</p>
