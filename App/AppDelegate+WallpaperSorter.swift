import Foundation

/// Sorting the library over the app's stores (`WallpaperSorter`). The Playlists page holds the switches.
extension AppDelegate {
    func makeWallpaperSorter(_ sorting: WallpaperSorting) -> WallpaperSorter {
        let sorter = WallpaperSorter(sorting, metadata: .shared)
        sorter.candidates = { [weak self] in
            // A library whose drive is away lists wallpapers whose files cannot be read.
            guard let self, let store = self.store, !self.shutdownInProgress, !self.shutdownComplete,
                  store.libraryLoadState == .loaded, LibraryDriveStatus.shared.disconnectedRoot == nil
            else { return [] }
            return store.librarySnapshot.wallpapers.map {
                .init(id: $0.id, preview: $0.previewPath.map { URL(fileURLWithPath: $0, isDirectory: false) })
            }
        }
        return sorter
    }
}
