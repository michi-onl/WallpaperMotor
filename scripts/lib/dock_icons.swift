// Writes the icons of a new account's Dock to a folder as `<section>-<position>.png`: Finder and the
// Dock's own list, the app at the given path, then Downloads and the Trash. `ReadmeShotTests` runs it:
//
//     swift dock_icons.swift <folder> <app> -AppleIconAppearanceTheme RegularLight
//
// It is its own process so that argument can give the icons macOS's default style on every Mac,
// whatever style its user chose.
import AppKit

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
let list = NSDictionary(contentsOfFile: "/System/Library/CoreServices/Dock.app/Contents/Resources/default.plist")
let apps = (list?["persistent-apps"] as? [NSDictionary] ?? [])
  .compactMap { $0.value(forKeyPath: "tile-data.file-data._CFURLString") as? String }
  // It also names apps that only some Macs come with.
  .filter { $0.hasPrefix("/System/") && FileManager.default.fileExists(atPath: $0) }
let icon = NSWorkspace.shared.icon(forFile:)
let sections = [
  (["/System/Library/CoreServices/Finder.app"] + apps).map(icon),
  [icon(CommandLine.arguments[2])],
  [icon(NSHomeDirectory() + "/Downloads"), NSImage(named: NSImage.trashEmptyName)!],
]
for (section, icons) in sections.enumerated() {
  for (position, icon) in icons.enumerated() {
    let rep = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: 128, pixelsHigh: 128, bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    icon.draw(in: NSRect(x: 0, y: 0, width: 128, height: 128))
    try rep.representation(using: .png, properties: [:])!
      .write(to: folder.appendingPathComponent(String(format: "%d-%02d.png", section, position)))
  }
}
