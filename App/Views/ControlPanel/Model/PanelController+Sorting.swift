import Foundation

extension PanelController {
  /// Tags wallpapers in one way, now and as they arrive. Turning it on makes a smart playlist for
  /// each tag that has none; turning it off keeps the tags and the playlists.
  func setSorting(_ sorter: WallpaperSorter, on: Bool) async throws {
    try await run(.immediateQueued) {
      if on {
        let names = switch sorter.sorting {
        case .mood: [L("Calm"), L("Energetic"), L("Neither")]
        case .work: [L("Professional"), L("Casual"), L("Unprofessional")]
        }
        for (tag, name) in zip(sorter.sorting.tags, names) {
          let query = SmartPlaylistQuery(requiredTags: [tag])
          guard !playlists.plans.contains(where: { $0.playlist.source == .smart && $0.playlist.smartQuery == query })
          else { continue }
          var playlist = DisplayPlaylist()
          playlist.mode = .rotate
          playlist.source = .smart
          playlist.smartQuery = query
          try playlists.savePlan(name: name, playlist: playlist)
        }
      }
      sorter.setOn(on)
    }
  }
}
