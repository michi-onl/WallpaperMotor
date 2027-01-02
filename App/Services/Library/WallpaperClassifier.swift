import CoreGraphics
import CoreML
import CryptoKit
import Foundation
import ImageIO

/// A way to divide the library by what the previews show. Each tag is a custom tag, which smart
/// playlists match in every language, so it is not translated.
enum WallpaperSorting: String, CaseIterable, Sendable {
    case mood, work

    var tags: [String] {
        switch self {
        case .mood: ["Calm", "Energetic", "Neither"]
        case .work: ["Professional", "Casual", "Unprofessional"]
        }
    }

    /// The tag for a wallpaper, from how much each looked-at frame leans to the first tag (0...1)
    /// and the manifest's tags. Every frame has to agree. Unclear is Neither for the mood and Casual
    /// for work, where Professional asks for the most certainty: a wrong one is seen at work.
    func tag(shares: [Float], manifestTags: [String]) -> String? {
        let manifest = Set(manifestTags.map { $0.lowercased() })
        // The rating can only rule a wallpaper out: most Workshop items say Everyone unchecked.
        if self == .work, !manifest.isDisjoint(with: ["questionable", "mature", "r-18"]) { return "Unprofessional" }
        guard let least = shares.min(), let most = shares.max() else { return nil }
        switch self {
        case .mood: return least >= 0.7 ? "Calm" : most <= 0.15 ? "Energetic" : "Neither"
        case .work:
            if least >= 0.9 { return manifest.contains("memes") ? "Casual" : "Professional" }
            return most <= 0.1 ? "Unprofessional" : "Casual"
        }
    }
}

/// Sorts pictures with CLIP ViT-B/32, on this Mac. The model is downloaded once and
/// kept in the cache folder; it stays in memory only as long as the classifier does.
actor WallpaperClassifier {
    /// A text CLIP compares pictures with, as the vector its text encoder gives
    /// (`App/Resources/SortingLabels.json`), so only the image encoder has to be downloaded.
    struct Label: Decodable, Sendable {
        let tag: String
        let vector: [Float]
    }

    /// Pinned by revision and by the checksum of its bytes. MIT, like the original from OpenAI.
    private static let source = URL(string: "https://huggingface.co/veszelovszki/cmdr-clip-vit-b32-coreml/resolve/d75098e638ead36ef9bf1a86ec866aae1f066ea0/clip-image-p8.mlpackage.zip")!
    private static let checksum = "61ff585ef207495b435e57b4f73e353d11a1820358f8c6fc3155257fb2b7d396"
    private static let side = 224

    private let model: MLModel
    private let labels: [Label]

    /// Downloads the model into `folder` unless it is there, and loads it.
    init(folder: URL = ClientPaths.sortingModelURL) async throws {
        labels = try Self.bundledLabels()
        let compiled = folder.appendingPathComponent("\(Self.checksum.prefix(16)).mlmodelc", isDirectory: true)
        if !FileManager.default.fileExists(atPath: compiled.path) { try await Self.install(at: compiled) }
        do {
            model = try await MLModel.load(contentsOf: compiled, configuration: MLModelConfiguration())
        } catch {
            // A damaged copy is downloaded again at the next try.
            try? FileManager.default.removeItem(at: compiled)
            throw error
        }
    }

    static func bundledLabels(in bundle: Bundle = .main) throws -> [Label] {
        guard let url = bundle.url(forResource: "SortingLabels", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode([Label].self, from: Data(contentsOf: url))
    }

    private static func install(at destination: URL) async throws {
        let files = FileManager.default
        let (archive, response) = try await URLSession(configuration: .ephemeral).download(from: source)
        defer { try? files.removeItem(at: archive) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let digest = SHA256.hash(data: try Data(contentsOf: archive, options: .mappedIfSafe))
        guard digest.map({ String(format: "%02x", $0) }).joined() == checksum else { throw DamagedDownload() }

        let staging = files.temporaryDirectory.appendingPathComponent("sorting-\(UUID().uuidString)", isDirectory: true)
        try files.createDirectory(at: staging, withIntermediateDirectories: true)
        defer { try? files.removeItem(at: staging) }
        // The system's tar reads zip archives too.
        let status = try await SteamCMDProcessRunner().run(
            executable: URL(fileURLWithPath: "/usr/bin/tar"), arguments: ["-xf", archive.path, "-C", staging.path],
            workingDirectory: staging, environment: [:], onOutput: { _ in })
        guard status == 0 else { throw DamagedDownload() }
        let compiled = try await MLModel.compileModel(at: staging.appendingPathComponent("clip-image.mlpackage"))
        defer { try? files.removeItem(at: compiled) }
        try files.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
        // The other sorting may have finished the same download first.
        guard !files.fileExists(atPath: destination.path) else { return }
        try files.moveItem(at: compiled, to: destination)
    }

    /// The tag of the wallpaper whose preview is at `url`, an animation by three of its frames; nil
    /// when it cannot be read.
    func tag(of url: URL, by sorting: WallpaperSorting) throws -> String? {
        var shares: [Float] = []
        if let source = CGImageSourceCreateWithURL(url as CFURL, nil) {
            let count = CGImageSourceGetCount(source)
            for frame in Set([0, count / 3, count * 2 / 3]) {
                guard let pixels = Self.pixels(of: source, frame: frame) else { continue }
                let input = try MLDictionaryFeatureProvider(dictionary: ["image": MLFeatureValue(shapedArray: pixels)])
                guard let output = try model.prediction(from: input).featureValue(for: "embedding")?
                    .shapedArrayValue(of: Float.self) else { throw CocoaError(.coderInvalidValue) }
                if let share = Self.share(of: output.scalars, among: labels, by: sorting) { shares.append(share) }
            }
        }
        // The preview lies in the wallpaper's own folder, beside its manifest.
        let manifest = url.deletingLastPathComponent().appendingPathComponent("project.json")
        let project = LibraryResolution.readObject(manifest) ?? [:]
        return sorting.tag(shares: shares, manifestTags: LibraryMetricsService.tags(project: project, approved: false))
    }

    /// How much a picture leans to the sorting's first tag: CLIP's own scale of 100, then softmax
    /// over the sorting's labels, summed over those of that tag.
    static func share(of embedding: [Float], among labels: [Label], by sorting: WallpaperSorting) -> Float? {
        let length = sqrt(embedding.reduce(0) { $0 + $1 * $1 })
        guard length > 0 else { return nil }
        let own = labels.filter { sorting.tags.contains($0.tag) }
        let scores = own.map { 100 * zip(embedding, $0.vector).reduce(0) { $0 + $1.0 * $1.1 } / length }
        let best = scores.max() ?? 0
        var first: Float = 0, all: Float = 0
        for (label, score) in zip(own, scores) {
            all += exp(score - best)
            if label.tag == sorting.tags[0] { first += exp(score - best) }
        }
        return first / all
    }

    /// The middle square of one frame as CLIP was trained on it, in planes of 0...1. The model
    /// normalizes the colors itself.
    private static func pixels(of source: CGImageSource, frame: Int) -> MLShapedArray<Float>? {
        guard let image = CGImageSourceCreateImageAtIndex(source, frame, nil),
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: space,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        else { return nil }
        let square = CGFloat(side)
        let scale = square / CGFloat(min(image.width, image.height))
        let size = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: square, height: square))
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(
            x: (square - size.width) / 2, y: (square - size.height) / 2, width: size.width, height: size.height))
        guard let bytes = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
        let count = side * side
        return MLShapedArray(unsafeUninitializedShape: [1, 3, side, side]) { planes, _ in
            for channel in 0..<3 {
                for pixel in 0..<count { planes[channel * count + pixel] = Float(bytes[pixel * 4 + channel]) / 255 }
            }
        }
    }

    struct DamagedDownload: LocalizedError {
        var errorDescription: String? { String(localized: "The downloaded model is damaged.") }
    }
}
