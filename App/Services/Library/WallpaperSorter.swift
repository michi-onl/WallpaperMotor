import Foundation
import Observation

/// Tags every wallpaper by its preview in one way (`WallpaperSorting`) once the user turns it on, and
/// each new one as it arrives, so a smart playlist of each tag fills itself. A wallpaper is sorted
/// once: a tag the user removes or changes stays that way.
///
/// Sorting takes a few hundredths of a second per wallpaper, so unlike rendering stills it does not
/// wait for mains power. The model is loaded for one run over the waiting wallpapers and released.
@MainActor
@Observable
final class WallpaperSorter {
    struct Candidate: Equatable, Sendable {
        let id: String
        /// Nil while the wallpaper has no preview; it is then left for later.
        let preview: URL?
    }

    enum Activity: Equatable, Sendable {
        case idle
        /// Downloading or loading the model.
        case preparing
        case sorting(done: Int, total: Int)
        /// Nothing is tried again until the user asks or the app starts again.
        case failed(String)
    }

    typealias Classify = @Sendable (URL) async throws -> String?

    let sorting: WallpaperSorting
    private var enabledKey: String { "WallpaperMachine.\(sorting.rawValue)Sorting" }
    /// The wallpapers already sorted.
    private var sortedKey: String { "WallpaperMachine.\(sorting.rawValue)Sorted" }

    private(set) var isOn: Bool
    private(set) var activity = Activity.idle

    /// The wallpapers in the library; empty while it is loading or its drive is away.
    @ObservationIgnored var candidates: @MainActor () -> [Candidate] = { [] }

    @ObservationIgnored private let metadata: WallpaperMetadataStore
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let prepare: @Sendable () async throws -> Classify
    @ObservationIgnored private var sorted: Set<String>
    @ObservationIgnored private var worker: Task<Void, Never>?

    init(
        _ sorting: WallpaperSorting, metadata: WallpaperMetadataStore,
        defaults: UserDefaults = ClientPreferences.defaults,
        prepare: (@Sendable () async throws -> Classify)? = nil
    ) {
        self.sorting = sorting
        self.metadata = metadata
        self.defaults = defaults
        self.prepare = prepare ?? {
            let classifier = try await WallpaperClassifier()
            return { try await classifier.tag(of: $0, by: sorting) }
        }
        isOn = defaults.bool(forKey: "WallpaperMachine.\(sorting.rawValue)Sorting")
        sorted = Set(defaults.stringArray(forKey: "WallpaperMachine.\(sorting.rawValue)Sorted") ?? [])
    }

    /// Turning it on also tries again after a failure. Turning it off keeps the tags.
    func setOn(_ on: Bool) {
        defaults.set(on, forKey: enabledKey)
        isOn = on
        worker?.cancel()
        worker = nil
        activity = .idle
        evaluate()
    }

    /// Turns it off and forgets what was sorted, as Reset all settings does.
    func reset() {
        setOn(false)
        sorted = []
        for key in [enabledKey, sortedKey] { defaults.removeObject(forKey: key) }
    }

    /// The library may have changed: sorts what is waiting.
    func evaluate() {
        guard isOn, worker == nil, activity == .idle else { return }
        let library = candidates()
        guard !library.isEmpty else { return }
        // One that left the library is sorted again if it returns; one that has a tag is done.
        remember(sorted.intersection(library.map(\.id)).union(library.map(\.id).filter(hasTag)))
        guard !waiting().isEmpty else { return }
        activity = .preparing
        worker = Task { [weak self] in await self?.work() }
    }

    /// Resolves once the run under way has ended, so a test never sleeps for it.
    func idle() async { await worker?.value }

    private func work() async {
        var outcome = Activity.idle
        do {
            let classify = try await prepare()
            var done = 0
            while !Task.isCancelled, let next = waiting().first {
                activity = .sorting(done: done, total: done + waiting().count)
                let tag = try await classify(next.preview)
                // Turned off, or the wallpaper was deleted, while its picture was looked at.
                guard !Task.isCancelled else { return }
                guard candidates().contains(where: { $0.id == next.id }) else { continue }
                if let tag, !hasTag(next.id) {
                    do { try metadata.addTag(tag, to: next.id) } catch {
                        AppLog.info("\(sorting.rawValue) sorting: \(next.id) was not tagged: \(error.localizedDescription)")
                    }
                }
                remember(sorted.union([next.id]))
                done += 1
            }
        } catch {
            outcome = .failed(error.localizedDescription)
            if !Task.isCancelled { AppLog.warn("\(sorting.rawValue) sorting stopped: \(error.localizedDescription)") }
        }
        // A cancelled run was replaced and must not touch the state of the next one.
        guard !Task.isCancelled else { return }
        worker = nil
        activity = outcome
    }

    private func waiting() -> [(id: String, preview: URL)] {
        candidates().compactMap { item in
            guard let preview = item.preview, !sorted.contains(item.id) else { return nil }
            return (item.id, preview)
        }
    }

    private func hasTag(_ id: String) -> Bool {
        metadata.metadata(for: id).customTags.contains { tag in
            sorting.tags.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
        }
    }

    private func remember(_ ids: Set<String>) {
        guard ids != sorted else { return }
        sorted = ids
        defaults.set(ids.sorted(), forKey: sortedKey)
    }
}
