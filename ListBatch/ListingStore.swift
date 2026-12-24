import Foundation
import SwiftUI

@MainActor final class ListingStore: ObservableObject {
    @Published private(set) var listings: [Listing] = []
    @Published var loadWarning: String?
    private let folder: URL

    init(directory: URL? = nil) {
        folder = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("ListBatch", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let urls = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            var failed = 0
            for url in urls where url.pathExtension == "json" {
                do {
                    let item = try JSONDecoder().decode(Listing.self, from: Data(contentsOf: url))
                    guard url.deletingPathExtension().lastPathComponent == item.id.uuidString else {
                        failed += 1; continue
                    }
                    listings.append(item)
                } catch { failed += 1 }
            }
            sort()
            if failed > 0 { loadWarning = "\(failed) saved item(s) could not be opened. Their files were left untouched." }
        } catch { loadWarning = "Could not open local storage: \(error.localizedDescription)" }
    }
    private func sort() { listings.sort { $0.updated > $1.updated } }
    func save(_ value: Listing) throws {
        var item = value
        item.updated = Date()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(item.id.uuidString + ".json")
        let data = try JSONEncoder().encode(item)
        try data.write(to: url, options: .atomic)
        if let index = listings.firstIndex(where: { $0.id == item.id }) { listings[index] = item }
        else { listings.append(item) }
        sort()
    }
    func delete(_ item: Listing) throws {
        try FileManager.default.removeItem(at: folder.appendingPathComponent(item.id.uuidString + ".json"))
        listings.removeAll { $0.id == item.id }
    }
}
