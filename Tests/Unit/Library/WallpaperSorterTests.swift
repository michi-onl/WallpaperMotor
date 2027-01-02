import XCTest
@testable import WallpaperMachine

@MainActor
final class WallpaperSorterTests: XCTestCase {
    private var defaults: UserDefaults!
    private var metadata: WallpaperMetadataStore!
    private var library: [WallpaperSorter.Candidate] = []

    override func setUpWithError() throws {
        try super.setUpWithError()
        defaults = try TemporaryDefaults.make(for: self).defaults
        metadata = WallpaperMetadataStore(defaults: defaults)
        library = [candidate("meadow"), candidate("party")]
    }

    override func tearDown() {
        defaults = nil
        metadata = nil
        super.tearDown()
    }

    private func candidate(_ id: String) -> WallpaperSorter.Candidate {
        .init(id: id, preview: URL(fileURLWithPath: "/previews/\(id)"))
    }

    private func makeSorter(
        _ sorting: WallpaperSorting = .mood,
        prepare: @escaping @Sendable () async throws -> WallpaperSorter.Classify = {
            { $0.lastPathComponent == "party" ? "Energetic" : $0.lastPathComponent == "broken" ? nil : "Calm" }
        }
    ) -> WallpaperSorter {
        let sorter = WallpaperSorter(sorting, metadata: metadata, defaults: defaults, prepare: prepare)
        sorter.candidates = { [weak self] in self?.library ?? [] }
        return sorter
    }

    private func tags(_ id: String) -> [String] { metadata.metadata(for: id).customTags }

    func testNothingIsSortedBeforeItIsTurnedOn() async {
        let sorter = makeSorter()
        sorter.evaluate()
        await sorter.idle()
        XCTAssertTrue(metadata.entries.isEmpty)
    }

    func testTurningItOnTagsTheLibraryAndLaterArrivals() async throws {
        try metadata.addTag("Mine", to: "meadow")
        let sorter = makeSorter()
        sorter.setOn(true)
        await sorter.idle()
        XCTAssertEqual(tags("meadow"), ["Mine", "Calm"])
        XCTAssertEqual(tags("party"), ["Energetic"])
        XCTAssertEqual(sorter.activity, .idle)

        library += [candidate("lake"), candidate("broken"), .init(id: "bare", preview: nil)]
        sorter.evaluate()
        await sorter.idle()
        XCTAssertEqual(tags("lake"), ["Calm"])
        XCTAssertEqual(tags("broken"), [])
        XCTAssertEqual(tags("bare"), [])
    }

    func testTheUsersOwnChoiceOfMoodStaysAcrossLaunches() async throws {
        try metadata.addTag("calm", to: "party")
        let sorter = makeSorter()
        sorter.setOn(true)
        await sorter.idle()
        XCTAssertEqual(tags("party"), ["calm"], "a wallpaper that has a mood is not sorted")

        metadata.removeTag("Calm", from: "meadow")
        metadata.removeTag("calm", from: "party")
        let relaunched = makeSorter()
        XCTAssertTrue(relaunched.isOn)
        relaunched.evaluate()
        await relaunched.idle()
        XCTAssertEqual(tags("meadow") + tags("party"), [], "a removed tag does not come back")
    }

    func testAFailureWaitsForTheUserInsteadOfDownloadingAgain() async {
        let attempts = Attempts()
        let sorter = makeSorter(prepare: {
            await attempts.add()
            throw WallpaperClassifier.DamagedDownload()
        })
        sorter.setOn(true)
        await sorter.idle()
        sorter.evaluate()
        await sorter.idle()
        guard case .failed = sorter.activity else { return XCTFail("the failure is shown") }
        var count = await attempts.count
        XCTAssertEqual(count, 1)
        sorter.setOn(true)
        await sorter.idle()
        count = await attempts.count
        XCTAssertEqual(count, 2)
    }

    func testTurningItOffStopsTheRun() async {
        let sorter = makeSorter(prepare: {
            try await Task.sleep(for: .seconds(60))
            return { _ in "Calm" }
        })
        sorter.setOn(true)
        sorter.setOn(false)
        await Task.yield()
        XCTAssertEqual(sorter.activity, .idle)
        XCTAssertTrue(metadata.entries.isEmpty)
    }

    func testBothSortingsTagAWallpaperOnTheirOwn() async {
        let mood = makeSorter()
        let work = makeSorter(.work, prepare: { { $0.lastPathComponent == "party" ? "Casual" : "Professional" } })
        mood.setOn(true)
        await mood.idle()
        XCTAssertFalse(work.isOn)
        work.setOn(true)
        await work.idle()
        XCTAssertEqual(tags("meadow"), ["Calm", "Professional"])
        XCTAssertEqual(tags("party"), ["Energetic", "Casual"])
    }

    func testAnUnclearMoodIsNeither() {
        func tag(_ shares: Float...) -> String? { WallpaperSorting.mood.tag(shares: shares, manifestTags: []) }
        XCTAssertEqual(tag(0.9, 0.8), "Calm")
        XCTAssertEqual(tag(0.1, 0), "Energetic")
        XCTAssertEqual(tag(0.5), "Neither")
        XCTAssertEqual(tag(0.9, 0.1), "Neither", "the frames disagree")
        XCTAssertNil(tag(), "an unreadable preview says nothing")
    }

    func testProfessionalNeedsEveryFrameAndTheManifestToAgree() {
        func tag(_ shares: Float..., manifest: [String] = ["Everyone"]) -> String? {
            WallpaperSorting.work.tag(shares: shares, manifestTags: manifest)
        }
        XCTAssertEqual(tag(0.95, 0.99), "Professional")
        XCTAssertEqual(tag(0.99, 0.6), "Casual")
        XCTAssertEqual(tag(0.8), "Casual")
        XCTAssertNil(tag())
        XCTAssertEqual(tag(0.05), "Unprofessional")
        XCTAssertEqual(tag(1, manifest: ["Memes", "Everyone"]), "Casual")
        for rating in ["Questionable", "Mature", "R-18"] {
            XCTAssertEqual(tag(1, manifest: ["Landscape", rating]), "Unprofessional")
        }
    }

    func testEveryLabelLeansToItsOwnTag() throws {
        let labels = try WallpaperClassifier.bundledLabels()
        for sorting in WallpaperSorting.allCases {
            let own = labels.filter { sorting.tags.contains($0.tag) }
            XCTAssertEqual(Set(own.map(\.tag)), Set(sorting.tags).subtracting(["Neither", "Casual"]))
            for label in own {
                XCTAssertEqual(label.vector.count, 512)
                let share = try XCTUnwrap(WallpaperClassifier.share(of: label.vector, among: labels, by: sorting))
                XCTAssertEqual(share > 0.5, label.tag == sorting.tags[0])
            }
            XCTAssertNil(WallpaperClassifier.share(of: [Float](repeating: 0, count: 512), among: labels, by: sorting))
        }
    }

    /// Downloads the pinned model (83 MB) and reads the bundled sample wallpaper with it.
    func testTheDownloadedModelReadsAPicture() async throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["WALLPAPER_MACHINE_NETWORK_TESTS"] == "1",
                          "live downloads are opt-in; set WALLPAPER_MACHINE_NETWORK_TESTS=1")
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let sample = try XCTUnwrap(Bundle.main.url(forResource: "StarterWallpaper", withExtension: nil))
        let classifier = try await WallpaperClassifier(folder: folder)
        let mood = try await classifier.tag(of: sample.appendingPathComponent("preview.jpg"), by: .mood)
        XCTAssertNotNil(mood, "an abstract picture has no right answer, but it gets one")
        let unreadable = try await classifier.tag(of: sample.appendingPathComponent("project.json"), by: .mood)
        XCTAssertNil(unreadable)
    }

    private actor Attempts {
        private(set) var count = 0
        func add() { count += 1 }
    }
}
