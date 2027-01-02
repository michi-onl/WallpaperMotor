import AVFoundation
import AppKit
import CoreImage
import XCTest

@testable import WallpaperMachine

/// Draws the READMEs' picture: the real panel, in a window that is never shown, over the bundled
/// wallpaper as it plays. It is not a check: without `WALLPAPER_MACHINE_README_SHOT` (the folder the
/// frames go to, set by `scripts/readme_shot.py`) it is skipped. Every picture in it comes from this
/// repository, so none needs a credit.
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

  private static let resources = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().appendingPathComponent("../../../Resources").standardizedFileURL
  private static let video = resources.appendingPathComponent("StarterWallpaper/Aurora.mp4")
  private static let framesPerSecond = 10
  private static let desktop = NSSize(width: 1000, height: 625)
  private static let pixelsPerPoint = 1.6
  private static let panelSize = NSSize(width: 1240, height: 800)

  func testDrawTheReadmePicture() async throws {
    guard let path = ProcessInfo.processInfo.environment["WALLPAPER_MACHINE_README_SHOT"] else {
      throw XCTSkip("set WALLPAPER_MACHINE_README_SHOT to a folder (scripts/readme_shot.py)")
    }
    let asset = AVURLAsset(url: Self.video)
    let seconds = try await asset.load(.duration).seconds
    let generator = AVAssetImageGenerator(asset: asset)
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    func frame(at seconds: Double) async throws -> CGImage {
      try await generator.image(at: CMTime(seconds: seconds, preferredTimescale: 600)).image
    }

    let panel = try await drawPanel(tintedFrom: [frame(at: 1), frame(at: 4), frame(at: 8)])
    // The video's end does not meet its start, so its last second fades into its first.
    let rate = Self.framesPerSecond
    let count = Int(seconds * Double(rate)) - rate
    for index in 0..<count {
      var wallpapers = [(image: try await frame(at: Double(index) / Double(rate)), opacity: 1.0)]
      if index < rate {
        let ending = try await frame(at: Double(count + index) / Double(rate))
        wallpapers.append((ending, 1 - Double(index) / Double(rate)))
      }
      try autoreleasepool {
        try Self.desktop(showing: wallpapers, panel: panel).write(
          to: URL(fileURLWithPath: path).appendingPathComponent(String(format: "%03d.png", index)))
      }
    }
  }

  // MARK: The panel

  /// The Library page with Aurora Drift playing, in the dark appearance.
  private func drawPanel(tintedFrom frames: [CGImage]) async throws -> NSImage {
    let bridge = Bridge(noPointer: .init())
    let panel = try PanelFixture(
      store: BridgeStore(bridge: bridge), bridge: bridge, displayTitles: .renderer)
    addTeardownBlock { @MainActor in await panel.shutdown() }

    let id = "aurora-drift"
    var entries = [
      try install(id, "Aurora Drift", picture: data("StarterWallpaper/preview.jpg"), in: panel),
      try install("christmas", "Christmas Night", .projectScene, picture: data("Seasonal/christmas-night.jpg"), in: panel),
      try install("halloween", "Halloween Night", .projectScene, picture: data("Seasonal/halloween-night.jpg"), in: panel),
    ]
    let tints: [(String, Double)] = [
      ("Copper Wave", 2.3), ("Ember Drift", 1.5), ("Jade Tide", -1.9), ("Lagoon", -0.9), ("Lime Current", -2.5),
      ("Rose Dune", 0.9), ("Silver Coast", -1.4), ("Violet Hour", 0.5), ("Winter Glow", -0.5),
    ]
    for (index, tint) in tints.enumerated() {
      let picture = try Self.tint(frames[index % frames.count], by: tint.1)
      entries.append(try install("tint\(index)", tint.0, picture: picture, in: panel))
    }
    let folder = panel.library.appendingPathComponent(id)
    try FileManager.default.copyItem(at: Self.video, to: folder.appendingPathComponent("Aurora.mp4"))
    try Data(#"{"type":"video","file":"Aurora.mp4","tags":["Abstract","Everyone"]}"#.utf8)
      .write(to: folder.appendingPathComponent("project.json"))

    let store = panel.store
    // The renderer's own form of a title, which names the live display (1).
    let display = "Built-in Retina Display (1 - Primary)"
    let options = BridgeSnapshotFixtures.options(
      wallpaperId: id, title: "Aurora Drift", kind: .video, properties: [],
      displayConfigurations: [
        InspectorRenderFixture.config("primary", display, mode: .fill, factor: 1, pan: (0.5, 0.5))
      ])
    bridge.options[id] = options
    store.librarySnapshot.wallpapers = entries
    store.settingsSnapshot.displays = [ShellFixtures.display("primary", display)]
    store.settingsSnapshot.sceneUpdateModes = [
      BridgeSceneUpdateModeReport(
        displayId: 1, displayName: display, wallpaperId: id, wallpaperTitle: "Aurora Drift",
        mode: "continuous", reasons: [])
    ]
    store.monitorInformationSnapshot.rows = [
      BridgeMonitorInfoRow(
        displayId: "primary", title: display, wallpaperId: id, wallpaperTitle: "Aurora Drift",
        mirrorTargetDisplayId: nil, mirrorTargetTitle: nil, scalingMode: "fill", targetFps: "30",
        audioResponse: false)
    ]
    store.appSnapshot = BridgeAppSnapshot(
      playbackState: .playing, selectedWallpaperId: id, activeWallpaperIds: [id], errors: [],
      heldWallpaperIds: [])
    panel.sceneAssets.available = true
    try await panel.start()
    panel.show()
    try await panel.loadLibrary()
    try await panel.settleLibrary()
    store.wallpaperOptionsSnapshot = options

    let host = ShellFixtureHost(panel: panel)
    defer { host.close() }
    host.setDark(true)
    host.layout(at: Self.panelSize)
    try await host.settle(2000)
    XCTAssertFalse(host.window.isVisible)
    // The frame view also holds the title bar and the toolbar.
    let view = try XCTUnwrap(host.window.contentView?.superview)
    let rep = try Self.bitmap(view.bounds.size, scale: 2)
    view.cacheDisplay(in: view.bounds, to: rep)
    let image = NSImage(size: rep.size)
    image.addRepresentation(rep)
    return image
  }

  private func data(_ resource: String) throws -> Data {
    try Data(contentsOf: Self.resources.appendingPathComponent(resource))
  }

  private func install(
    _ id: String, _ title: String, _ kind: BridgeWallpaperKind = .video, picture: Data,
    in panel: PanelFixture
  ) throws -> BridgeWallpaperEntry {
    let folder = panel.library.appendingPathComponent(id, isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let preview = folder.appendingPathComponent("preview.jpg")
    try picture.write(to: preview)
    return BridgeWallpaperEntry(
      id: id, title: title, kind: kind, supported: true, active: false, selected: false,
      previewPath: preview.path)
  }

  /// `image` with its hues turned by `angle` radians, as JPEG data.
  private static func tint(_ image: CGImage, by angle: Double) throws -> Data {
    let turned = CIImage(cgImage: image).applyingFilter("CIHueAdjust", parameters: ["inputAngle": angle])
    let output = try XCTUnwrap(CIContext().createCGImage(turned, from: turned.extent))
    return try XCTUnwrap(
      NSBitmapImageRep(cgImage: output).representation(using: .jpeg, properties: [.compressionFactor: 0.9]))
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

  /// One frame as PNG data: `wallpapers` filling the desktop, each over the one before, a menu bar,
  /// and the panel in the middle.
  private static func desktop(
    showing wallpapers: [(image: CGImage, opacity: Double)], panel: NSImage
  ) throws -> Data {
    let rep = try bitmap(desktop, scale: pixelsPerPoint)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    let context = try XCTUnwrap(NSGraphicsContext(bitmapImageRep: rep))
    NSGraphicsContext.current = context
    context.imageInterpolation = .high

    for (wallpaper, opacity) in wallpapers {
      let fill = max(desktop.width / Double(wallpaper.width), desktop.height / Double(wallpaper.height))
      let size = NSSize(width: Double(wallpaper.width) * fill, height: Double(wallpaper.height) * fill)
      context.cgContext.setAlpha(opacity)
      context.cgContext.draw(
        wallpaper,
        in: CGRect(
          x: (desktop.width - size.width) / 2, y: (desktop.height - size.height) / 2,
          width: size.width, height: size.height))
    }
    context.cgContext.setAlpha(1)

    let bar = 30.0
    NSColor.black.withAlphaComponent(0.12).setFill()
    NSRect(x: 0, y: desktop.height - bar, width: desktop.width, height: bar).fill(using: .sourceOver)
    var x = 16.0
    for title in ["Finder", "File", "Edit", "View", "Go", "Window", "Help"] {
      x += drawMenuTitle(title, weight: title == "Finder" ? .bold : .medium, at: x, bar: bar) + 18
    }
    drawMenuTitle("9:41", weight: .medium, at: desktop.width - 44, bar: bar)

    let scale = 790 / panelSize.width
    let frame = NSRect(
      x: (desktop.width - 790) / 2, y: (desktop.height - bar - panelSize.height * scale) / 2,
      width: 790, height: panelSize.height * scale)
    let outline = NSBezierPath(roundedRect: frame, xRadius: 14, yRadius: 14)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = .black.withAlphaComponent(0.5)
    shadow.shadowBlurRadius = 45 * pixelsPerPoint
    shadow.shadowOffset = NSSize(width: 0, height: -19 * pixelsPerPoint)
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
        ovalIn: NSRect(
          x: frame.minX + (19 + 23 * Double(index)) * scale, y: frame.maxY - 33 * scale,
          width: 14 * scale, height: 14 * scale)
      ).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    NSColor.white.withAlphaComponent(0.16).setStroke()
    outline.stroke()
    return try XCTUnwrap(rep.representation(using: .png, properties: [:]))
  }

  /// Draws a menu bar title and returns its width.
  @discardableResult
  private static func drawMenuTitle(
    _ title: String, weight: NSFont.Weight, at x: Double, bar: Double
  ) -> Double {
    let text = NSAttributedString(
      string: title,
      attributes: [.font: NSFont.systemFont(ofSize: 13, weight: weight), .foregroundColor: NSColor.white])
    let size = text.size()
    text.draw(at: NSPoint(x: x, y: desktop.height - (bar + size.height) / 2))
    return size.width
  }
}
