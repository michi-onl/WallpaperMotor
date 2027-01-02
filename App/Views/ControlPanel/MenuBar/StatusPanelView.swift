import SwiftUI

/// The popover's root: the panel in the app's theme and the panel's live language, over the
/// controller of this opening and its image pipeline.
struct StatusPanelRoot: View {
  let controller: StatusPanelController
  /// Optional height cap computed from the anchor screen's `visibleFrame`; nil lets the panel draw
  /// at its natural height without scrolling.
  var maxHeight: CGFloat? = nil

  var body: some View {
    StatusPanelView(maxHeight: maxHeight)
      .environment(controller)
      .environment(\.panelImages, controller.images)
      .environment(\.panelIsVisible, controller.isStarted)
      .panelTheme(theme: .shared, locale: .shared)
  }
}

/// The panel a click on the menu bar icon opens: the chosen display's wallpaper with its state,
/// favorite heart and transport, its own volume and Mute all wallpapers, a quick switcher of eight wallpapers,
/// and the way to the control panel, Settings and Quit. Scaling and the energy use are under More
/// options.
///
/// Covers start with stamped stills. While the popover is visible, eligible local previews can
/// play over those stills without running the wallpaper renderer.
struct StatusPanelView: View {
  static let width: CGFloat = 320
  static let coverPointSize: CGFloat = width - 32

  var maxHeight: CGFloat? = nil

  @Environment(StatusPanelController.self) private var controller
  @Environment(\.displayScale) private var displayScale
  @Environment(\.panelTheme) private var theme

  var body: some View {
    StatusPanelContainerLayout(width: Self.width, maxHeight: maxHeight) {
      bodyArea
      footerArea
    }
    .frame(width: Self.width, alignment: .leading)
    .onChange(of: displayScale, initial: true) { _, scale in
      controller.setCoverDisplayScale(scale)
    }
    .announcesChanges(of: controller.failure)
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier("status-panel")
  }

  /// Fits naturally when the body fits above the footer, and scrolls inside `ScrollView` when the
  /// anchor screen's `maxHeight` caps the popover so `preferredContentSize` never collapses.
  @ViewBuilder
  private var bodyArea: some View {
    if maxHeight != nil {
      ViewThatFits(in: .vertical) {
        scrollableContent
        ScrollView(.vertical) {
          scrollableContent
        }
        .scrollBounceBehavior(.basedOnSize)
      }
    } else {
      scrollableContent
    }
  }

  private var scrollableContent: some View {
    let panel = controller.panel
    return VStack(alignment: .leading, spacing: 14) {
      if panel.showsDisplayPicker {
        StatusPanelDisplayPicker()
      }
      if panel.state == .unavailable {
        Text("WallpaperMachine is still starting, or its renderer could not start. Try again in a moment.")
          .font(.system(size: 12))
          .foregroundStyle(theme.surface.onGlass.color)
          .fixedSize(horizontal: false, vertical: true)
      } else if let display = panel.playbackTarget {
        StatusPanelNowPlaying()
        StatusPanelTransport(display: display)
        StatusPanelSound()
        StatusPanelSwitcher(display: display)
        if panel.offersScaling || controller.hasEnergy { StatusPanelOptions(display: display) }
      }
      if let update = panel.update {
        Button { controller.openUpdates() } label: {
          Label {
            Text(verbatim: L("WallpaperMachine \(update.version) Available…"))
              .font(.system(size: 12, weight: .medium))
              .fixedSize(horizontal: false, vertical: true)
          } icon: { Image(systemName: "arrow.down.circle") }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.accent.accent.color)
        .disabled(!update.canCheck)
        .panelDisabledOpacity(update.canCheck)
        .accessibilityIdentifier("status-panel-update")
      }
    }
    .padding(.horizontal, 16)
    .padding(.top, 16)
    .padding(.bottom, 14)
    .frame(width: Self.width, alignment: .leading)
  }

  private var footerArea: some View {
    VStack(alignment: .leading, spacing: 12) {
      Divider()
      StatusPanelFooter()
      if let failure = controller.failure {
        Text(verbatim: failure)
          .font(.system(size: 11.5))
          .foregroundStyle(theme.surface.danger.color)
          .fixedSize(horizontal: false, vertical: true)
          .textSelection(.enabled)
      }
    }
    .padding(.horizontal, 16)
    .padding(.bottom, 16)
    .frame(width: Self.width, alignment: .leading)
  }
}

/// Lays out the scrollable body above a pinned footer: shrinks to their natural height when they
/// fit within `maxHeight`, and caps at `maxHeight` while keeping the footer pinned otherwise.
private struct StatusPanelContainerLayout: Layout {
  let width: CGFloat
  let maxHeight: CGFloat?

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    guard subviews.count == 2 else { return .zero }
    let width = proposal.width ?? self.width
    let footer = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil))
    let naturalBody = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
    let naturalTotal = ceil(naturalBody.height + footer.height)
    let cap = min(proposal.height ?? .infinity, maxHeight ?? .infinity)
    return CGSize(width: width, height: min(naturalTotal, cap))
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    guard subviews.count == 2 else { return }
    let footer = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
    let bodyHeight = max(0, bounds.height - footer.height)
    subviews[0].place(
      at: CGPoint(x: bounds.minX, y: bounds.minY),
      anchor: .topLeading,
      proposal: ProposedViewSize(width: bounds.width, height: bodyHeight))
    subviews[1].place(
      at: CGPoint(x: bounds.minX, y: bounds.minY + bodyHeight),
      anchor: .topLeading,
      proposal: ProposedViewSize(width: bounds.width, height: footer.height))
  }
}

/// Two displays share a segmented control; three or more switch to a compact menu so display names
/// are never squeezed down to unreadable fragments.
private struct StatusPanelDisplayPicker: View {
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let panel = controller.panel
    if panel.usesCompactDisplayPicker {
      let current = panel.displays.first { $0.id == panel.displayID }
      let selection = Binding<String>(
        get: { panel.displayID ?? "" },
        set: { controller.chooseDisplay($0) })
      Menu {
        Picker(selection: selection) {
          ForEach(panel.displays) { display in
            Text(verbatim: display.shortTitle).tag(display.id)
          }
        } label: {
          Text("Display")
        }
        .pickerStyle(.inline)
      } label: {
        HStack(spacing: 6) {
          Image(systemName: "display")
            .foregroundStyle(theme.surface.onGlass.color)
          Text(verbatim: current?.shortTitle ?? panel.displayTitle)
            .lineLimit(1)
            .truncationMode(.tail)
          Spacer(minLength: 4)
          Image(systemName: "chevron.up.chevron.down")
            .font(.panel(.mark))
            .foregroundStyle(theme.surface.onGlass.color)
        }
      }
      .menuStyle(.button)
      .menuIndicator(.hidden)
      .buttonStyle(.panelSecondary(size: .regular, expands: true))
      .help(current?.title ?? panel.displayTitle)
      .accessibilityLabel(Text("Display"))
      .accessibilityValue(Text(verbatim: current?.title ?? panel.displayTitle))
      .accessibilityIdentifier("status-panel-displays")
    } else {
      SettingsSegmentedControl(
        segments: panel.displays.map {
          .init(value: $0.id, title: $0.shortTitle, help: $0.title)
        },
        selection: panel.displayID
      ) { controller.chooseDisplay($0) }
      .accessibilityLabel(Text("Display"))
      .accessibilityIdentifier("status-panel-displays")
    }
  }
}

/// The wallpaper at 16:9 with its title and state on it, the playlist menu and the heart in its top
/// corners. Clicking it opens the Control Panel with this wallpaper selected in the inspector. What
/// went wrong, and what an empty display needs, is under it.
private struct StatusPanelNowPlaying: View {
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme
  @State private var isHovering = false

  private let width = StatusPanelView.coverPointSize
  private let coverShape = RoundedRectangle(cornerRadius: TileGridLayout.pictureCornerRadius, style: .continuous)

  var body: some View {
    let panel = controller.panel
    VStack(alignment: .leading, spacing: 10) {
      if let wallpaper = panel.wallpaper {
        artwork(wallpaper)
          .overlay(alignment: .topLeading) { playlist.padding(8).padding(.trailing, 40) }
          .overlay(alignment: .topTrailing) { heart(wallpaper).padding(8) }
      } else {
        cover
        VStack(alignment: .leading, spacing: 3) {
          Text(verbatim: panel.emptyTitle)
            .font(.panel(.headline))
            .foregroundStyle(theme.surface.text.color)
            .lineLimit(2)
          Text(verbatim: panel.stateLine)
            .font(.panel(.footnote))
            .foregroundStyle(theme.surface.onGlass.color)
            .lineLimit(3)
            .help(panel.statusExplanation)
            .accessibilityValue(Text(verbatim: panel.statusExplanation))
          playlist
        }
        .fixedSize(horizontal: false, vertical: true)
      }
      if let playback = panel.playback {
        StatusPanelRecovery(playback: playback, change: panel.change)
      }
    }
  }

  private var cover: some View {
    let height = (width * 9 / 16).rounded()
    return NowPlayingCover(
      source: controller.panel.wallpaper.flatMap(controller.cover(for:)), width: width,
      height: height, cornerRadius: TileGridLayout.pictureCornerRadius
    ) {
      StatusPanelPreview(wallpaper: controller.panel.wallpaper, isHovering: isHovering)
    }
    // Clipping an aspect-filled image leaves its inner hit area outside the visible cover; keep
    // hit testing off the image itself and confine clicks to the clipped 16:9 frame below.
    .allowsHitTesting(false)
    .frame(width: width, height: height)
  }

  private func artwork(_ wallpaper: StatusPanelModel.Wallpaper) -> some View {
    let panel = controller.panel
    return Button {
      controller.openWallpaperInInspector()
    } label: {
      cover
        .overlay(alignment: .bottom) { caption(wallpaper) }
        .clipShape(coverShape)
        .overlay { coverShape.strokeBorder(isHovering ? theme.accent.accent.color : .clear, lineWidth: 1.5) }
        .contentShape(coverShape)
    }
    .buttonStyle(.plain)
    .onHover { isHovering = $0 }
    .help(L("Open in Control Panel"))
    .accessibilityLabel(Text(verbatim: wallpaper.title))
    .accessibilityValue(Text(verbatim: panel.statusExplanation))
    .accessibilityHint(Text("Open in Control Panel"))
    .accessibilityIdentifier("status-panel-artwork")
  }

  /// White on a scrim that is already at full strength where the first line starts, so the words
  /// stay readable on a bright picture.
  private func caption(_ wallpaper: StatusPanelModel.Wallpaper) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(verbatim: wallpaper.title)
        .font(.panel(.headline))
        .lineLimit(2)
      Text(verbatim: controller.panel.stateLine)
        .font(.panel(.footnote))
        .lineLimit(2)
        .help(controller.panel.statusExplanation)
    }
    .multilineTextAlignment(.leading)
    .foregroundStyle(theme.surface.markGlyph.color)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, 12)
    .padding(.top, 24)
    .padding(.bottom, 10)
    .background {
      VStack(spacing: 0) {
        LinearGradient(colors: [.clear, theme.surface.scrimStrong.color], startPoint: .top, endPoint: .bottom)
          .frame(height: 24)
        theme.surface.scrimStrong.color
      }
    }
  }

  @ViewBuilder
  private var playlist: some View {
    let panel = controller.panel
    if let display = panel.playbackTarget, panel.playlist != nil || !panel.savedPlaylists.isEmpty {
      StatusPanelPlaylistBadge(display: display, badge: panel.playlist, plans: panel.savedPlaylists)
    }
  }

  private func heart(_ wallpaper: StatusPanelModel.Wallpaper) -> some View {
    let isFavorite = controller.panel.isFavorite
    let key = controller.key("favorite", id: wallpaper.id)
    let label = isFavorite ? L("Remove from favorites") : L("Add to favorites")
    return Button {
      controller.launch(key) { try await controller.toggleFavorite(wallpaper.id) }
    } label: {
      Image(systemName: isFavorite ? "heart.fill" : "heart")
        .font(.panel(.control))
        .foregroundStyle(isFavorite ? theme.surface.markHeart.color : theme.surface.markGlyph.color)
        .frame(width: 30, height: 30)
        .background(theme.surface.markFill.color, in: Circle())
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .disabled(controller.isBusy(key))
    .help(label)
    .accessibilityLabel(Text(verbatim: label))
    .accessibilityIdentifier("status-panel-favorite")
    .accessibilityAddTraits(isFavorite ? .isSelected : [])
  }
}

/// The display's playlist menu, available on an empty display as soon as a plan is saved.
struct StatusPanelPlaylistBadge: View {
  let display: WallpaperDisplayTarget
  let badge: StatusPanelModel.PlaylistBadge?
  let plans: [PlaylistPlan]

  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  static func colors(active: Bool, theme: PanelTheme) -> (ink: PanelColor, fill: PanelColor) {
    active ? (theme.accent.onPrimary, theme.accent.primary) : (theme.surface.text, theme.surface.badge)
  }

  var body: some View {
    let colors = Self.colors(active: badge?.isPaused == false, theme: theme)
    let label = badge?.accessibilityText ?? L("Saved playlists")
    Menu {
      if let badge {
        if badge.isPaused {
          Button("Resume playlist") { perform(.resume) }
        } else {
          Button("Pause") { perform(.pause) }
        }
        Button("Stop") { perform(.stop) }
      }
      if !plans.isEmpty {
        Section("Saved playlists") {
          ForEach(plans) { plan in
            Button { perform(.apply(plan: plan.id)) } label: { Text(verbatim: plan.name) }
          }
        }
      }
    } label: {
      HStack(spacing: 4) {
        Image(systemName: badge?.systemImage ?? "list.bullet")
        Text(verbatim: badge.map { $0.isPaused ? "\($0.title) · \(L("Playlist paused"))" : $0.title } ?? label)
          .lineLimit(1)
        Image(systemName: "chevron.down")
      }
      .font(.panel(.badge))
      .foregroundStyle(colors.ink.color)
      .padding(.horizontal, 7)
      .padding(.vertical, 3)
      .background(colors.fill.color, in: Capsule())
      .overlay { Capsule().strokeBorder(theme.surface.muted.color, lineWidth: 1) }
      .contentShape(Capsule())
    }
    .menuStyle(.button)
    .menuIndicator(.hidden)
    .buttonStyle(.plain)
    .disabled(controller.isBusy(controller.key("playlist")))
    .help(label)
    .accessibilityLabel(Text("Playlist"))
    .accessibilityValue(Text(verbatim: label))
    .accessibilityIdentifier("status-panel-playlist")
  }

  private func perform(_ action: PlaylistPlaybackAction) {
    controller.launch(controller.key("playlist")) {
      try await controller.controlPlaylist(action, on: display)
    }
  }
}

/// Previous, play or pause, next and a random wallpaper: the menu's commands for the display. Play
/// and pause act on every display, which the button says while there are several.
private struct StatusPanelTransport: View {
  let display: WallpaperDisplayTarget
  @Environment(StatusPanelController.self) private var controller

  var body: some View {
    let panel = controller.panel
    let plays = panel.isPaused || !panel.canTogglePlayback
    HStack(spacing: 4) {
      button(
        "previous", "backward.fill", L("Previous"), help: L("Previous wallpaper"), isEnabled: panel.canPrevious
      ) { try await controller.previous(on: display) }
      button(
        "playback", plays ? "play.fill" : "pause.fill",
        panel.showsDisplayPicker
          ? plays ? L("Resume all") : L("Pause all")
          : plays ? L("Resume") : L("Pause"),
        help: !panel.canTogglePlayback
          ? L("No wallpaper playing")
          : panel.isPaused ? L("Resume wallpaper playback") : L("Pause wallpaper playback"),
        isEnabled: panel.canTogglePlayback, identifier: "toggle"
      ) { try await controller.togglePlayback() }
      button(
        "next", "forward.fill", L("Next"), help: L("Next wallpaper"), isEnabled: panel.canNext
      ) { try await controller.next(on: display) }
      button(
        "random", "dice", L("Random"), help: L("Random wallpaper"), isEnabled: panel.canRandom
      ) { try await controller.randomWallpaper(on: display) }
    }
  }

  private func button(
    _ action: String, _ systemImage: String, _ title: String, help: String, isEnabled: Bool,
    identifier: String? = nil, run: @escaping @MainActor () async throws -> Void
  ) -> some View {
    let key = controller.key(action)
    return Button {
      controller.launch(key, operation: run)
    } label: {
      VStack(spacing: 4) {
        Image(systemName: systemImage)
          .font(.panel(.headline))
          .frame(height: 18)
        Text(verbatim: title)
          .font(.panel(.caption))
          .lineLimit(1)
          .minimumScaleFactor(0.8)
      }
      .padding(.horizontal, 2)
      .padding(.vertical, 6)
    }
    .buttonStyle(NowPlayingControlStyle())
    .disabled(!isEnabled || controller.isBusy(key))
    .help(help)
    .accessibilityLabel(Text(verbatim: help))
    .accessibilityIdentifier("status-panel-\(identifier ?? action)")
  }
}

/// The wallpaper's own mute and volume, as the inspector sets them, locked while all are muted. That
/// switch is always under them, so nothing below moves when it is used or More options opens.
private struct StatusPanelSound: View {
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let panel = controller.panel
    VStack(alignment: .leading, spacing: 8) {
      if let wallpaper = panel.wallpaper, let display = panel.playbackTarget {
        volumeRow(wallpaper.id, on: display)
      }
      StatusPanelMuteAll()
    }
  }

  private func volumeRow(_ wallpaperID: String, on display: WallpaperDisplayTarget) -> some View {
    let volume = controller.volume
    let ownMute = volume?.muted ?? false
    let mutesAll = controller.panel.wallpapersMuted
    let silent = mutesAll || ownMute
    let key = controller.key("mute")
    return HStack(spacing: 8) {
      NowPlayingControl(
        systemImage: silent ? "speaker.slash.fill" : "speaker.wave.2.fill",
        label: ownMute ? L("Unmute") : L("Mute this wallpaper"),
        isEnabled: volume != nil && !mutesAll && !controller.isBusy(key),
        identifier: "status-panel-mute"
      ) {
        controller.launch(key, policy: .latestWins) {
          try await controller.setMuted(!ownMute, for: wallpaperID, on: display)
        }
      }
      .frame(width: 32)
      if let volume {
        DraggableSlider(
          value: volume.volume * 100, range: 0...100, step: 1, isInline: true,
          format: { InspectorWording.percent($0 / 100) }, accessibilityLabel: L("Volume"),
          onRelease: { setVolume($0 / 100, for: wallpaperID, on: display) },
          onStep: { setVolume($0 / 100, for: wallpaperID, on: display) }
        ) { output in
          Text(verbatim: output)
            .font(.panel(.footnote).monospacedDigit())
            .foregroundStyle(theme.surface.onGlass.color)
            .frame(width: 36, alignment: .trailing)
            .accessibilityHidden(true)
        }
        .id(volume.wallpaperID).id(display)
        .disabled(silent)
      } else {
        // Keep the row's height while the first read is on its way, without a thumb at 0%.
        Spacer(minLength: 0)
      }
    }
    .help(
      mutesAll
        ? L("Mute all wallpapers is on. Turn it off to change the volume.")
        : L("Default sound settings for this wallpaper. Settings → Displays can set volume and mute separately for each display."))
  }

  private func setVolume(
    _ fraction: Double, for wallpaperID: String, on display: WallpaperDisplayTarget
  ) -> Task<Void, Never> {
    controller.launch(PanelActionCoordinator.key("statusPanel.volume", id: wallpaperID), policy: .latestWins) {
      try await controller.setVolume(fraction, for: wallpaperID, on: display)
    }
  }
}

/// The switch that silences every wallpaper on every display.
private struct StatusPanelMuteAll: View {
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let isOn = controller.panel.wallpapersMuted
    HStack(spacing: 8) {
      Group {
        // Circled, so it is not taken for the wallpaper's own speaker right above it.
        Image(systemName: "speaker.slash.circle.fill")
          .font(.panel(.headline))
          .frame(width: 32)
        Text("Mute all wallpapers")
          .font(.panel(.callout))
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .foregroundStyle(theme.surface.text.color)
      .accessibilityHidden(true)
      Toggle(isOn: Binding(
        get: { isOn },
        set: { muted in
          controller.launch(controller.key("muteAll"), policy: .latestWins) {
            try await controller.setWallpapersMuted(muted)
          }
        }
      )) {
        Text("Mute all wallpapers")
      }
      .toggleStyle(.switch)
      .labelsHidden()
      .controlSize(.small)
      .disabled(controller.isBusy(controller.key("muteAll")))
      .accessibilityLabel(Text("Mute all wallpapers"))
      .accessibilityIdentifier("status-panel-mute-all")
    }
  }
}

/// What is set once and then left alone, folded away: how the wallpaper is scaled and the energy
/// the app uses, which is measured only while this is open.
private struct StatusPanelOptions: View {
  let display: WallpaperDisplayTarget
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme
  @State private var isHovering = false

  var body: some View {
    let panel = controller.panel
    let isOpen = controller.showsOptions
    VStack(alignment: .leading, spacing: 8) {
      Button { controller.toggleOptions() } label: {
        HStack(spacing: 8) {
          Text("More options").font(.panel(.label))
          Spacer(minLength: 0)
          Image(systemName: "chevron.right")
            .font(.panel(.badge))
            .rotationEffect(.degrees(isOpen ? 90 : 0))
        }
        .foregroundStyle(theme.surface.text.color)
        .padding(.horizontal, 8)
        .frame(height: 30)
        .background(
          isHovering ? theme.surface.selected.color : .clear, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .onHover { isHovering = $0 }
      .accessibilityValue(isOpen ? Text("Expanded") : Text("Collapsed"))
      .accessibilityIdentifier("status-panel-options")
      if isOpen {
        VStack(alignment: .leading, spacing: 10) {
          if panel.offersScaling, let wallpaper = panel.wallpaper?.id {
            // A new identity for each wallpaper and display, so a choice still on its way for one
            // never shows on another.
            StatusPanelScaling(wallpaperID: wallpaper, display: display)
              .id(wallpaper).id(display)
          }
          if controller.hasEnergy { StatusPanelEnergy() }
        }
        .padding(12)
        .background(theme.surface.hover.color, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
      }
    }
  }
}

/// How the shown wallpaper is drawn on the chosen display: the inspector's **Scaling mode** menu,
/// saved at once, and the **Scale percentage** slider, applied when the thumb is released or moved
/// by a key, as Settings › Displays applies it. A factor above 1 holds the thumb at 100% and the readout says
/// the factor's own percentage (`ScaleSlider.readout`); letting the thumb go there changes nothing.
///
/// Both controls show the value last asked for until its save has finished (`RequestedValue`), so a
/// quick second choice is compared with the first instead of the saved value and is never dropped.
/// Until the wallpaper's options have been read, the row keeps its place without a value.
private struct StatusPanelScaling: View {
  let wallpaperID: String
  let display: WallpaperDisplayTarget

  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme
  @State private var mode = RequestedValue<BridgeScalingMode>()
  @State private var factor = RequestedValue<Double>()

  var body: some View {
    let scaling = controller.scaling
    let shownMode = scaling.map { mode.shown(saved: $0.mode) }
    VStack(alignment: .leading, spacing: 10) {
      HStack(spacing: 8) {
        Text("Scaling mode")
          .font(.panel(.callout))
          .foregroundStyle(theme.surface.text.color)
          .fixedSize()
          .accessibilityHidden(true)
        Spacer(minLength: 0)
        modeMenu(shownMode)
      }
      if let scaling {
        let shownFactor = factor.shown(saved: scaling.factor)
        DraggableSlider(
          value: ScaleSlider.percent(for: shownFactor), range: ScaleSlider.range, step: 1,
          format: { InspectorWording.percent(ScaleSlider.readout(thumb: $0, current: shownFactor)) },
          accessibilityLabel: L("Scale percentage"), onRelease: slide, onStep: slide
        ) { output in
          header(output: output)
        }
        .help(L("Shrinks the wallpaper to a percentage of its size after scaling. It sets Scale factor: 80% is a factor of 0.8."))
      } else {
        // Keep the caption and the row's height while the first read is on its way, without
        // showing the thumb at a value nobody chose.
        VStack(alignment: .leading, spacing: 4) {
          header(output: "")
          PanelSlider(
            value: ScaleSlider.range.upperBound, range: ScaleSlider.range, step: 1,
            accessibilityLabel: L("Scale percentage"), accessibilityValue: "", events: PanelSliderEvents()
          )
          .opacity(0)
          .accessibilityHidden(true)
          .disabled(true)
        }
      }
    }
    .help(L("How this wallpaper is scaled on this display, applied at once. The Control Panel also sets an exact scale factor and position."))
  }

  /// Every mode, with a check by the one on show, which the button names.
  private func modeMenu(_ shown: BridgeScalingMode?) -> some View {
    Menu {
      Picker(selection: Binding(get: { shown ?? .fill }, set: choose)) {
        ForEach(StatusPanelModel.scalingModes, id: \.self) { mode in
          Text(verbatim: InspectorWording.scalingModeName(mode)).tag(mode)
        }
      } label: {
        Text("Scaling mode")
      }
      .pickerStyle(.inline)
    } label: {
      HStack(spacing: 4) {
        Text(verbatim: shown.map(InspectorWording.scalingModeName) ?? "")
          .lineLimit(1)
          .truncationMode(.tail)
        Image(systemName: "chevron.up.chevron.down").font(.panel(.mark))
      }
    }
    .menuStyle(.button)
    .menuIndicator(.hidden)
    .buttonStyle(ToolbarCapsuleButtonStyle())
    .disabled(shown == nil)
    .help(shown.map(InspectorWording.scalingModeName) ?? L("Scaling mode"))
    .accessibilityLabel(Text("Scaling mode"))
    .accessibilityValue(Text(verbatim: shown.map(InspectorWording.scalingModeName) ?? ""))
    .accessibilityIdentifier("status-panel-scaling-mode")
  }

  private func header(output: String) -> some View {
    HStack(spacing: 8) {
      Text("Scale percentage")
        .font(.panel(.callout))
        .foregroundStyle(theme.surface.text.color)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
      Text(verbatim: output)
        .font(.panel(.footnote).monospacedDigit())
        .foregroundStyle(theme.surface.onGlass.color)
        .accessibilityHidden(true)
    }
  }

  private func choose(_ chosen: BridgeScalingMode) {
    guard let saved = controller.scaling?.mode, chosen != mode.shown(saved: saved) else { return }
    mode.ask(chosen)
    let (wallpaperID, display) = (wallpaperID, display)
    let task = controller.launch(
      PanelActionCoordinator.key("statusPanel.scalingMode", id: wallpaperID, displayID: display.id),
      policy: .latestWins
    ) {
      try await controller.setScalingMode(chosen, for: wallpaperID, on: display)
    }
    // Saved or refused: the menu shows the saved mode again once nothing newer waits.
    Task { @MainActor in
      await task.value
      mode.answered(chosen)
    }
  }

  /// The thumb settled on `percent`, by a release or a key step.
  private func slide(_ percent: Double) -> Task<Void, Never>? {
    guard let saved = controller.scaling?.factor,
      let chosen = ScaleSlider.factor(for: percent, current: factor.shown(saved: saved))
    else { return nil }
    factor.ask(chosen)
    let (wallpaperID, display) = (wallpaperID, display)
    let task = controller.launch(
      PanelActionCoordinator.key("statusPanel.scalingFactor", id: wallpaperID, displayID: display.id),
      policy: .latestWins
    ) {
      try await controller.setScalingFactor(chosen, for: wallpaperID, on: display)
    }
    Task { @MainActor in
      await task.value
      factor.answered(chosen)
    }
    return task
  }
}

/// Eight wallpapers to change to in one click, from the favorites, the ones used on the display
/// recently or the whole library, and a button that draws eight others.
private struct StatusPanelSwitcher: View {
  let display: WallpaperDisplayTarget
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)
  /// Two rows of tiles, so the panel keeps its height when another tab holds fewer.
  private static let gridHeight = ((StatusPanelView.coverPointSize - 18) / 4 * 10 / 16 * 2 + 6).rounded(.up)

  var body: some View {
    let panel = controller.panel
    if panel.isLibraryEmpty {
      Text("Your wallpaper library is empty")
        .font(.panel(.callout))
        .foregroundStyle(theme.surface.onGlass.color)
    } else {
      VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 6) {
          SettingsSegmentedControl(
            segments: [
              .init(value: StatusPanelModel.StripSource.favorites, title: L("Favorites")),
              .init(value: .recent, title: L("Recent"), help: L("Recently used")),
              .init(value: .all, title: L("Library"), help: L("All wallpapers")),
            ],
            selection: panel.stripSource
          ) { controller.chooseStripSource($0) }
          .accessibilityLabel(Text("Wallpapers"))
          .accessibilityIdentifier("status-panel-source")
          NowPlayingControl(
            systemImage: "arrow.triangle.2.circlepath", label: L("Show other wallpapers"),
            isEnabled: panel.canShowOthers, identifier: "status-panel-shuffle"
          ) { controller.showOtherWallpapers() }
          .frame(width: 32)
        }
        Group {
          if panel.strip.isEmpty {
            Text(verbatim: emptyText(panel.stripSource))
              .font(.panel(.callout))
              .foregroundStyle(theme.surface.onGlass.color)
              .fixedSize(horizontal: false, vertical: true)
          } else {
            LazyVGrid(columns: columns, spacing: 6) {
              ForEach(panel.strip) { wallpaper in
                StatusPanelThumbnail(
                  display: display, wallpaper: wallpaper, isShown: wallpaper.id == panel.wallpaper?.id)
              }
            }
          }
        }
        .frame(maxWidth: .infinity, minHeight: Self.gridHeight, alignment: .topLeading)
      }
    }
  }

  private func emptyText(_ source: StatusPanelModel.StripSource) -> String {
    switch source {
    case .favorites: L("Click the heart on a wallpaper to add it to your favorites.")
    case .recent: L("No recent wallpapers for this display. Apply a wallpaper to start its history.")
    case .all: L("No wallpaper in your library can play.")
    }
  }
}

/// One wallpaper of the quick switcher: its cover, lit on hover and ringed while the display shows
/// it. A click applies it to the display.
private struct StatusPanelThumbnail: View {
  let display: WallpaperDisplayTarget
  let wallpaper: StatusPanelModel.Wallpaper
  let isShown: Bool

  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme
  @State private var isHovering = false

  var body: some View {
    let key = controller.key("apply", id: wallpaper.id)
    let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
    Button {
      controller.launch(key) { try await controller.apply(wallpaper.id, on: display) }
    } label: {
      ZStack {
        theme.surface.mediaWell.color
        PanelImage(source: controller.cover(for: wallpaper), pointSize: 72, contentMode: .fill)
        StatusPanelPreview(wallpaper: wallpaper, isHovering: isHovering)
      }
      .aspectRatio(16 / 10, contentMode: .fit)
      .clipShape(shape)
      .overlay {
        shape.strokeBorder(
          isShown ? theme.accent.accent.color : isHovering ? theme.surface.line.color : theme.surface.divider.color,
          lineWidth: isShown ? 2 : isHovering ? 1 : 0.5)
      }
      .contentShape(shape)
    }
    .buttonStyle(.plain)
    .disabled(controller.isBusy(key))
    .onHover { isHovering = $0 }
    .help(wallpaper.title)
    .accessibilityLabel(Text(verbatim: wallpaper.title))
    .accessibilityAddTraits(isShown ? .isSelected : [])
  }
}

/// What this app draws now, as Settings › Performance › Energy use measures it, while More
/// options is open. Its own view, so a reading every two seconds redraws only this row.
private struct StatusPanelEnergy: View {
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      if let energy = controller.energy { StatusPanelEnergyReading(reading: energy) }
      if let rate = controller.frameRate {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
          Text("Wallpaper frame rate").font(.panel(.callout)).frame(maxWidth: .infinity, alignment: .leading)
          switch rate {
          case .unavailable: Text("Unavailable")
          case .measuring: Text("Measuring…")
          case .measured(let fps): Text("\(fps) fps").monospacedDigit().foregroundStyle(theme.surface.text.color)
          }
        }
        .font(.system(size: 11.5))
        .foregroundStyle(theme.surface.onGlass.color)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("status-panel-frame-rate")
      }
    }
  }
}

/// The figure with its grade's colour on one line; the grade and the battery share, or a caveat in
/// their place, below. CPU and GPU are in the tooltip and what VoiceOver reads; the row is not announced as it
/// changes, which would speak every two seconds.
struct StatusPanelEnergyReading: View {
  let reading: EnergyReadout

  @Environment(\.panelTheme) private var theme

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      HStack(alignment: .firstTextBaseline, spacing: 8) {
        Text("Energy use")
          .font(.panel(.callout))
          .foregroundStyle(theme.surface.text.color)
          .frame(maxWidth: .infinity, alignment: .leading)
        switch reading.status {
        case .unavailable: Text("Unavailable on this Mac")
        case .measuring: Text("Measuring…")
        case .ready:
          if reading.caveats.isEmpty, let level = reading.level {
            Circle().fill(tint(for: level)).frame(width: 7, height: 7)
          }
          Text(verbatim: EnergyReadout.milliwatts(reading.totalMilliwatts))
            .monospacedDigit()
            .lineLimit(1)
            .fixedSize()
        }
      }
      if reading.status == .ready {
        let note = reading.caveats.first?.title
          ?? [reading.levelTitle, reading.batteryShareNote].compactMap { $0 }.joined(separator: " · ")
        if !note.isEmpty {
          // Under the figure it explains: on glass both lines share one ink, so on the left it reads as a title.
          Text(verbatim: note)
            .multilineTextAlignment(.trailing)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
      } else if reading.status == .measuring {
        // Holds the note's line, so the panel does not grow when the first reading arrives.
        Text(verbatim: " ")
      }
    }
    .font(.panel(.footnote))
    .foregroundStyle(theme.surface.onGlass.color)
    .frame(maxWidth: .infinity, alignment: .leading)
    .help(reading.summary)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text("Energy use"))
    .accessibilityValue(Text(verbatim: reading.summary))
    .accessibilityIdentifier("status-panel-energy")
  }

  private func tint(for level: EnergyLevel) -> Color {
    switch level {
    case .low: theme.surface.approved.color
    case .medium: theme.surface.warning.color
    case .high: theme.surface.danger.color
    }
  }
}

/// The control panel, Settings and Quit. Each closes the panel before it acts.
private struct StatusPanelFooter: View {
  @Environment(StatusPanelController.self) private var controller

  var body: some View {
    HStack(spacing: 6) {
      Button {
        controller.openControlPanel()
      } label: {
        Text("Open WallpaperMachine").frame(maxWidth: .infinity)
      }
      .accessibilityIdentifier("status-panel-control-panel")
      Button {
        controller.openSettings()
      } label: {
        Image(systemName: "gearshape")
      }
      .help(L("Settings"))
      .accessibilityLabel(Text("Settings"))
      .accessibilityIdentifier("status-panel-settings")
      Button {
        controller.quit()
      } label: {
        Image(systemName: "power")
      }
      .help(L("Quit WallpaperMachine"))
      .accessibilityLabel(Text("Quit WallpaperMachine"))
      .accessibilityIdentifier("status-panel-quit")
    }
    .buttonStyle(ToolbarCapsuleButtonStyle())
  }
}

/// Show problems inline. The tooltip and accessibility value retain long
/// messages, while the action stays next to the problem it can resolve.
private struct StatusPanelRecovery: View {
  let playback: DisplayPlayback
  let change: WallpaperChangeStatus?
  @Environment(StatusPanelController.self) private var controller
  @Environment(\.panelTheme) private var theme

  var body: some View {
    let recovery = controller.key("recoverPlayback")
    let retry = controller.key("retryAutomation")
    if let detail = playback.detail, !detail.isEmpty {
      message(detail)
    }
    if let title = playback.recoveryTitle {
      Button {
        controller.launch(recovery) { try await controller.recoverPlayback(playback) }
      } label: { Text(verbatim: title) }
      .buttonStyle(.panelCardLink)
      .disabled(controller.isBusy(recovery))
      .accessibilityIdentifier("status-panel-recover")
    }
    if let failure = change?.failure {
      message(failure)
      if let key = change?.retryKey {
        Button("Retry automatic change") {
          controller.launch(retry) { try await controller.retryAutomation(playback, key: key) }
        }
        .buttonStyle(.panelCardLink)
        .disabled(controller.isBusy(retry))
        .accessibilityIdentifier("status-panel-retry-automation")
      }
    }
  }

  private func message(_ text: String) -> some View {
    Text(verbatim: text)
      .font(.panel(.footnote))
      .foregroundStyle(theme.surface.onGlass.color)
      .lineLimit(2)
      .fixedSize(horizontal: false, vertical: true)
      .help(text)
      .accessibilityHidden(true)
  }
}

extension StatusPanelModel.Panel {
  @MainActor var emptyTitle: String {
    if case .display(let local) = state, local.isMissing {
      return local.wallpaperID ?? L("Wallpaper unavailable")
    }
    return L("Nothing on this display")
  }

  @MainActor var statusExplanation: String {
    [stateLine, playback?.detail, change?.sourceLabel, change?.holdLabel, change?.nextLabel,
     change?.maskedScheduleLabel, change?.failure].compactMap { $0 }.joined(separator: "\n")
  }

  /// The line under the title: the wallpaper's kind and what holds it, or what to do with an empty
  /// display: pick from the switcher below, or, with nothing in it to pick, find one in the
  /// control panel, which the footer opens.
  @MainActor var stateLine: String {
    let status: String =
      switch state {
      case .unavailable: L("Starting…")
      case .switching: L("Changing wallpaper…")
      case .empty:
        strip.isEmpty
          ? L("Open WallpaperMachine to find a wallpaper and apply it.")
          : L("Choose a wallpaper below to show it here.")
      case .paused: L("Playback paused")
      case .held(let hold): hold.text
      case .display(let local): local.status
      case .playing: L("Playback running")
      }
    guard let wallpaper, state != .empty else { return status }
    return "\(wallpaper.kind.label) · \(status)"
  }
}

extension StatusPanelModel.Hold {
  /// The rule's own words where it has them (Playback & Power's), and what holds wallpapers otherwise.
  @MainActor var text: String {
    switch self {
    case .libraryDrive: L("The wallpaper library’s drive is disconnected. Wallpapers are stopped.")
    case .condition(let condition): condition.statusText
    case .onBattery: L("On battery. Wallpapers are paused.")
    case .rule(stopped: false): L("A playback rule is in effect. Wallpapers are paused.")
    case .rule(stopped: true): L("A playback rule is in effect. Wallpapers are stopped.")
    }
  }
}

extension StatusPanelModel.PlaylistBadge {
  /// What the playlist plays, matching `NowPlayingRotation.title`.
  @MainActor var title: String {
    switch kind {
    case .dayNight: L("Day and night")
    case .rotate(let source, _):
      switch source {
      case .all: L("All wallpapers")
      case .favorites: L("Favorites")
      case .list(let count): L("This display’s list (\(count))")
      case .collection(let name): name
      case .smart: L("Smart playlist")
      case .missingCollection: L("A collection that no longer exists")
      }
    }
  }

  /// Full accessible description matching `NowPlayingPlaylistButton`.
  @MainActor var accessibilityText: String {
    isPaused ? "\(L("Playlist: \(title)")) · \(L("Playlist paused"))" : L("Playlist: \(title)")
  }
}
