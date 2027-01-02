import AVFoundation
import AppKit
import CoreImage
import XCTest

@testable import WallpaperMachine

/// Draws the READMEs' picture: the real panel, in a window that is never shown, on a Mac desktop that
/// moves from one Workshop wallpaper to the next. It is not a check: without
/// `WALLPAPER_MACHINE_README_SHOT` (the folder the frames go to, set by `scripts/readme_shot.py`) it is
/// skipped. That folder's `wallpapers` holds the library to show, one folder per Workshop item with
/// its `project.json` and preview; those with a `clip.mp4` take turns on the desktop.
@MainActor
final class ReadmeShotTests: PanelTestCase {
  /// The panel bridge without a renderer: it cannot export a preview, which the inspector asks a
  /// video for to learn its length.
  private final class Bridge: LayoutSnapshotBridge {
    override func wallpaperPreview(
      wallpaperId: String, displayId: String, pending: [BridgePropertyEdit],
      pendingEngineOptions: [BridgeEngineOptionEdit]
    ) async throws -> BridgeWallpaperPreview { throw CancellationError() }
  }

  private struct Project: Decodable {
    let title: String
    let type: String
    let preview: String
  }

  private struct Item {
    let folder: URL
    let project: Project
    var id: String { folder.lastPathComponent }
    var kind: BridgeWallpaperKind { project.type.lowercased() == "video" ? .video : .projectScene }
    var clip: URL { folder.appendingPathComponent("clip.mp4") }
  }

  /// One wallpaper's turn: its clip, and the panel and menu bar as they are while it plays.
  private struct Turn {
    let clip: AVAssetImageGenerator
    let panel: NSImage
    let menuColor: NSColor
  }

  private static let framesPerSecond = 10
  /// How long each wallpaper plays, the fade into it included, and the length of that fade.
  private static let turnSeconds = 6.0
  private static let fadeSeconds = 1.5
  /// A 16-inch MacBook Pro's desktop at its default resolution.
  private static let desktop = NSSize(width: 1728, height: 1117)
  private static let pixelsPerPoint = 1280 / desktop.width
  private static let panelSize = NSSize(width: 1240, height: 800)

  func testDrawTheReadmePicture() async throws {
    guard let path = ProcessInfo.processInfo.environment["WALLPAPER_MACHINE_README_SHOT"] else {
      throw XCTSkip("set WALLPAPER_MACHINE_README_SHOT to a folder (scripts/readme_shot.py)")
    }
    let output = URL(fileURLWithPath: path)
    let items = try Self.items(in: output.appendingPathComponent("wallpapers").resolvingSymlinksInPath())
    let played = items.filter { FileManager.default.fileExists(atPath: $0.clip.path) }
    try XCTSkipIf(played.isEmpty, "no wallpaper has a clip.mp4")

    let panels = try await drawPanels(items, playing: played)
    var turns: [Turn] = []
    for (item, panel) in zip(played, panels) {
      let clip = AVAssetImageGenerator(asset: AVURLAsset(url: item.clip))
      clip.requestedTimeToleranceBefore = .zero
      clip.requestedTimeToleranceAfter = .zero
      turns.append(
        Turn(clip: clip, panel: panel, menuColor: try Self.menuColor(over: await Self.frame(of: clip, at: 0))))
    }
    let dock = try Self.dockIcons(writtenTo: output.appendingPathComponent("dock"))
    let rate = Double(Self.framesPerSecond)
    let perTurn = Int(Self.turnSeconds * rate)
    for index in 0..<(perTurn * turns.count) {
      let seconds = Double(index % perTurn) / rate
      let turn = turns[index / perTurn]
      var layers = [(turn: turn, seconds: seconds, opacity: 1.0)]
      if seconds < Self.fadeSeconds {
        // The wallpaper before plays on under the fade. The first one fades in over the last, so the
        // picture starts again without a jump.
        let fade = seconds / Self.fadeSeconds
        layers[0].opacity = fade * fade * (3 - 2 * fade)
        layers.insert(
          (turns[(index / perTurn + turns.count - 1) % turns.count], Self.turnSeconds + seconds, 1), at: 0)
      }
      var desktops: [(wallpaper: CGImage, turn: Turn, opacity: Double)] = []
      for layer in layers {
        desktops.append((try await Self.frame(of: layer.turn.clip, at: layer.seconds), layer.turn, layer.opacity))
      }
      try autoreleasepool {
        // The window shows the new wallpaper at once, as the app does; only the desktop fades.
        try Self.draw(desktops, panel: turn.panel, dock: dock).write(
          to: output.appendingPathComponent(String(format: "%03d.png", index)))
      }
    }
  }

  private static func items(in folder: URL) throws -> [Item] {
    try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
      .filter { !$0.lastPathComponent.hasPrefix(".") }
      .map {
        Item(
          folder: $0,
          project: try JSONDecoder().decode(
            Project.self, from: Data(contentsOf: $0.appendingPathComponent("project.json"))))
      }
      .sorted { $0.project.title.localizedStandardCompare($1.project.title) == .orderedAscending }
  }

  private static func frame(of clip: AVAssetImageGenerator, at seconds: Double) async throws -> CGImage {
    try await clip.image(at: CMTime(seconds: seconds, preferredTimescale: 600)).image
  }

  // MARK: The panel

  /// The Library page in the light appearance, a new Mac's, once per wallpaper in `played` with that one playing.
  private func drawPanels(_ items: [Item], playing played: [Item]) async throws -> [NSImage] {
    let bridge = Bridge(noPointer: .init())
    let panel = try PanelFixture(
      store: BridgeStore(bridge: bridge), bridge: bridge, displayTitles: .renderer)
    addTeardownBlock { @MainActor in await panel.shutdown() }

    let store = panel.store
    try FileManager.default.createDirectory(at: panel.library, withIntermediateDirectories: true)
    store.librarySnapshot.wallpapers = try items.map {
      let folder = panel.library.appendingPathComponent($0.id)
      try FileManager.default.copyItem(at: $0.folder, to: folder)
      return BridgeWallpaperEntry(
        id: $0.id, title: $0.project.title, kind: $0.kind, supported: true, active: false, selected: false,
        previewPath: folder.appendingPathComponent($0.project.preview).path)
    }
    // The renderer's own form of a title, which names the live display (1).
    let display = "Built-in Retina Display (1 - Primary)"
    store.settingsSnapshot.displays = [ShellFixtures.display("primary", display)]
    let options = played.map {
      BridgeSnapshotFixtures.options(
        wallpaperId: $0.id, title: $0.project.title, kind: $0.kind, properties: [],
        displayConfigurations: [
          InspectorRenderFixture.config("primary", display, mode: .fill, factor: 1, pan: (0.5, 0.5))
        ])
    }
    for option in options { bridge.options[option.wallpaperId] = option }
    func play(_ item: Item) {
      store.settingsSnapshot.sceneUpdateModes = [
        BridgeSceneUpdateModeReport(
          displayId: 1, displayName: display, wallpaperId: item.id, wallpaperTitle: item.project.title,
          mode: "continuous", reasons: [])
      ]
      store.monitorInformationSnapshot.rows = [
        BridgeMonitorInfoRow(
          displayId: "primary", title: display, wallpaperId: item.id, wallpaperTitle: item.project.title,
          mirrorTargetDisplayId: nil, mirrorTargetTitle: nil, scalingMode: "fill", targetFps: "30",
          audioResponse: false)
      ]
      store.appSnapshot = BridgeAppSnapshot(
        playbackState: .playing, selectedWallpaperId: item.id, activeWallpaperIds: [item.id], errors: [],
        heldWallpaperIds: [])
    }
    play(played[0])
    panel.sceneAssets.available = true
    panel.workshop.refreshSceneAssetsReadiness()
    try await panel.start()
    panel.show()
    try await panel.loadLibrary()
    try await panel.settleLibrary()

    let host = ShellFixtureHost(panel: panel)
    defer { host.close() }
    host.setDark(false)
    host.layout(at: Self.panelSize)
    var images: [NSImage] = []
    for (item, option) in zip(played, options) {
      play(item)
      store.wallpaperOptionsSnapshot = option
      try await host.settle(2000)
      XCTAssertFalse(host.window.isVisible)
      // The frame view also holds the title bar and the toolbar.
      let view = try XCTUnwrap(host.window.contentView?.superview)
      let rep = try Self.bitmap(view.bounds.size, scale: 2)
      view.cacheDisplay(in: view.bounds, to: rep)
      let image = NSImage(size: rep.size)
      image.addRepresentation(rep)
      images.append(image)
    }
    return images
  }

  // MARK: The desktop

  private static func bitmap(_ size: NSSize, scale: Double) throws -> NSBitmapImageRep {
    let rep = try XCTUnwrap(
      NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
    rep.size = size
    return rep
  }

  /// One frame as PNG data: each of `desktops` over the one before.
  private static func draw(
    _ desktops: [(wallpaper: CGImage, turn: Turn, opacity: Double)], panel: NSImage,
    dock: [[NSImage]]
  ) throws -> Data {
    let rep = try bitmap(desktop, scale: pixelsPerPoint)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    let context = try XCTUnwrap(NSGraphicsContext(bitmapImageRep: rep))
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    for (wallpaper, turn, opacity) in desktops {
      context.cgContext.saveGState()
      context.cgContext.setAlpha(opacity)
      context.cgContext.beginTransparencyLayer(auxiliaryInfo: nil)
      let fill = max(desktop.width / Double(wallpaper.width), desktop.height / Double(wallpaper.height))
      let size = NSSize(width: Double(wallpaper.width) * fill, height: Double(wallpaper.height) * fill)
      let frame = CGRect(
        x: (desktop.width - size.width) / 2, y: (desktop.height - size.height) / 2,
        width: size.width, height: size.height)
      context.cgContext.draw(wallpaper, in: frame)
      drawMenuBar(turn.menuColor)
      drawDock(dock, over: wallpaper, filling: frame)
      context.cgContext.endTransparencyLayer()
      context.cgContext.restoreGState()
    }
    drawPanel(panel)
    return try XCTUnwrap(rep.representation(using: .png, properties: [:]))
  }

  private static func drawPanel(_ panel: NSImage) {
    let frame = NSRect(
      x: (desktop.width - panelSize.width) / 2,
      y: dockHeight + (desktop.height - menuBarHeight - dockHeight - panelSize.height) / 2,
      width: panelSize.width, height: panelSize.height)
    let outline = NSBezierPath(roundedRect: frame, xRadius: 22, yRadius: 22)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = .black.withAlphaComponent(0.5)
    shadow.shadowBlurRadius = 60 * pixelsPerPoint
    shadow.shadowOffset = NSSize(width: 0, height: -24 * pixelsPerPoint)
    shadow.set()
    NSColor.black.setFill()
    outline.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState()
    outline.addClip()
    panel.draw(in: frame)
    // A window that was never shown has grey buttons.
    for (index, color) in [0xFF5F57, 0xFEBC2E, 0x28C840].enumerated() {
      NSColor(
        red: Double(color >> 16) / 255, green: Double(color >> 8 & 0xFF) / 255,
        blue: Double(color & 0xFF) / 255, alpha: 1
      ).setFill()
      NSBezierPath(
        ovalIn: NSRect(x: frame.minX + 19 + 23 * Double(index), y: frame.maxY - 33, width: 14, height: 14)
      ).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    NSColor.white.withAlphaComponent(0.16).setStroke()
    outline.stroke()
  }

  // MARK: The menu bar and the Dock, as on a new Mac

  private static let menuBarHeight = 37.0

  /// Black or white, whichever macOS would pick to read over the top of `wallpaper`.
  private static func menuColor(over wallpaper: CGImage) throws -> NSColor {
    let image = CIImage(cgImage: wallpaper)
    let top = CGRect(x: 0, y: image.extent.maxY * 0.965, width: image.extent.width, height: image.extent.maxY * 0.035)
    let average = image.applyingFilter("CIAreaAverage", parameters: [kCIInputExtentKey: CIVector(cgRect: top)])
    let color = try XCTUnwrap(NSBitmapImageRep(ciImage: average).colorAt(x: 0, y: 0))
    return color.brightnessComponent > 0.65 ? .black : .white
  }

  /// The app's own menus on the left; its status item and a new Mac's on the right.
  private static func drawMenuBar(_ color: NSColor) {
    let middle = desktop.height - menuBarHeight / 2
    func draw(_ symbol: NSImage?, endingAt x: Double) -> Double {
      guard let symbol else { return x }
      let image = NSImage(size: symbol.size, flipped: false) { rect in
        symbol.draw(in: rect)
        color.set()
        rect.fill(using: .sourceAtop)
        return true
      }
      image.draw(in: NSRect(
        x: x - image.size.width, y: middle - image.size.height / 2,
        width: image.size.width, height: image.size.height))
      return x - image.size.width - 18
    }
    func symbol(_ name: String, _ size: Double = 15) -> NSImage? {
      NSImage(systemSymbolName: name, accessibilityDescription: nil)?
        .withSymbolConfiguration(.init(pointSize: size, weight: .medium))
    }
    func text(_ title: String, _ weight: NSFont.Weight = .medium) -> NSAttributedString {
      NSAttributedString(
        string: title, attributes: [.font: NSFont.systemFont(ofSize: 14, weight: weight), .foregroundColor: color])
    }

    var x = 20.0
    if let apple = symbol("apple.logo", 16) { x = draw(apple, endingAt: x + apple.size.width) + 18 + apple.size.width + 20 }
    for title in ["WallpaperMachine", "File", "Edit", "View", "Wallpaper", "Window", "Help"] {
      let menu = text(title, title == "WallpaperMachine" ? .bold : .medium)
      menu.draw(at: NSPoint(x: x, y: middle - menu.size().height / 2))
      x += menu.size().width + 21
    }
    // The day the clips were recorded, which some of the wallpapers show too.
    let clock = text("Sat Jan 2  9:41 AM")
    x = desktop.width - 16 - clock.size().width
    clock.draw(at: NSPoint(x: x, y: middle - clock.size().height / 2))
    x -= 16
    for extra in [symbol("switch.2"), symbol("magnifyingglass"), symbol("wifi"), symbol("battery.100percent", 17)] {
      x = draw(extra, endingAt: x)
    }
    _ = draw(NSImage(named: "TrayIcon"), endingAt: x)
  }

  private static let dockHeight = 72.0

  /// The icons of each section of a new account's Dock, with this app running in the middle section.
  private static func dockIcons(writtenTo folder: URL) throws -> [[NSImage]] {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let script = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent().appendingPathComponent("../../../scripts/lib/dock_icons.swift").standardizedFileURL
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    process.arguments = [
      "swift", script.path, folder.path, Bundle.main.bundlePath, "-AppleIconAppearanceTheme", "RegularLight",
    ]
    // Only what the compiler needs: the test host's own variables would reach it too.
    process.environment = ["PATH": "/usr/bin:/bin", "HOME": NSHomeDirectory()]
    try process.run()
    process.waitUntilExit()
    XCTAssertEqual(process.terminationStatus, 0, "dock_icons.swift")
    let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
      .sorted { $0.lastPathComponent < $1.lastPathComponent }
    return try (0..<3).map { section in
      try files.filter { $0.lastPathComponent.hasPrefix("\(section)-") }
        .map { try XCTUnwrap(NSImage(contentsOf: $0)) }
    }
  }

  private static func drawDock(_ sections: [[NSImage]], over wallpaper: CGImage, filling frame: CGRect) {
    let tile = 48.0, gap = 6.0, divider = 17.0, inset = 9.0
    let count = Double(sections.joined().count)
    let width = count * tile + (count - Double(sections.count)) * gap
      + Double(sections.count - 1) * divider + 2 * inset
    let bar = NSRect(x: (desktop.width - width) / 2, y: 6, width: width, height: tile + 2 * inset)
    let outline = NSBezierPath(roundedRect: bar, xRadius: 20, yRadius: 20)

    NSGraphicsContext.saveGraphicsState()
    outline.addClip()
    let image = CIImage(cgImage: wallpaper)
    let scale = image.extent.width / frame.width
    let behind = CGRect(
      x: (bar.minX - frame.minX) * scale, y: (bar.minY - frame.minY) * scale,
      width: bar.width * scale, height: bar.height * scale)
    let blurred = image.clampedToExtent()
      .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 14 * scale]).cropped(to: behind)
    NSCIImageRep(ciImage: blurred).draw(in: bar)
    NSColor.white.withAlphaComponent(0.18).setFill()
    bar.fill(using: .sourceOver)
    NSGraphicsContext.restoreGraphicsState()
    NSColor.white.withAlphaComponent(0.28).setStroke()
    outline.stroke()

    var x = bar.minX + inset
    for (index, section) in sections.enumerated() {
      if index > 0 {
        NSColor.white.withAlphaComponent(0.35).setFill()
        NSRect(x: x - gap + divider / 2, y: bar.minY + 14, width: 1, height: bar.height - 28).fill(using: .sourceOver)
        x += divider - gap
      }
      for (position, icon) in section.enumerated() {
        icon.draw(in: NSRect(x: x, y: bar.minY + inset, width: tile, height: tile))
        // Finder and this app are running.
        if position == 0, index < 2 {
          NSColor.white.withAlphaComponent(0.85).setFill()
          NSBezierPath(ovalIn: NSRect(x: x + tile / 2 - 2, y: bar.minY + 3, width: 4, height: 4)).fill()
        }
        x += tile + gap
      }
    }
  }
}
