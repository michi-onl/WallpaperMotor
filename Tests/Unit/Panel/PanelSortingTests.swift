import XCTest

@testable import WallpaperMachine

@MainActor
final class PanelSortingTests: PanelTestCase {
  func testTurningItOnMakesOneSmartPlaylistForEachTag() async throws {
    try pinPanelLanguageToEnglish()
    let panel = try makeController()
    defer { Task { await panel.shutdown() } }
    let sorter = WallpaperSorter(.mood, metadata: panel.metadata, defaults: panel.defaults, prepare: { { _ in "Calm" } })
    panel.sorters = [sorter]
    let controller = panel.controller

    try await controller.setSorting(sorter, on: true)
    XCTAssertTrue(sorter.isOn)
    XCTAssertEqual(panel.playlists.plans.map(\.name), ["Calm", "Energetic", "Neither"])
    XCTAssertEqual(panel.playlists.plans.map(\.playlist.smartQuery?.requiredTags), [["Calm"], ["Energetic"], ["Neither"]])

    try await controller.setSorting(sorter, on: false)
    XCTAssertFalse(sorter.isOn)
    XCTAssertEqual(panel.playlists.plans.count, 3, "the playlists stay")
    try await controller.setSorting(sorter, on: true)
    XCTAssertEqual(panel.playlists.plans.count, 3, "and are not made twice")

    let work = WallpaperSorter(.work, metadata: panel.metadata, defaults: panel.defaults, prepare: { { _ in nil } })
    try await controller.setSorting(work, on: true)
    XCTAssertEqual(panel.playlists.plans.suffix(3).map(\.name), ["Professional", "Casual", "Unprofessional"])
    XCTAssertTrue(sorter.isOn, "each sorting has its own switch")
  }
}
