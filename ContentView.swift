
import Foundation

enum WallpaperType: String, Codable {
    case video
    case tendies
    case livePhoto
}

enum WallpaperStatus: String, Codable {
    case imported
    case processing
    case ready
    case error
}

struct Wallpaper: Identifiable, Codable {
    var id: UUID
    var name: String
    var type: WallpaperType
    var status: WallpaperStatus
    var fileName: String
    var dateCreated: Date
    var isFavorite: Bool

    init(
        name: String,
        type: WallpaperType,
        fileName: String
    ) {
        self.id = UUID()
        self.name = name
        self.type = type
        self.status = .imported
        self.fileName = fileName
        self.dateCreated = Date()
        self.isFavorite = false
    }
}

import Foundation

final class WallpaperStorage {
    static let shared = WallpaperStorage()

    private init() {}

    private var directory: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("Wallpapers")
    }

    func prepare() throws {
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
    }

    func save(
        data: Data,
        name: String
    ) throws -> URL {
        try prepare()

        let url = directory.appendingPathComponent(name)
        try data.write(to: url, options: .atomic)

        return url
    }

    func allFiles() throws -> [URL] {
        try prepare()

        return try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
    }

    func delete(_ url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }
}
