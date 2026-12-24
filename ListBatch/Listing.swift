import Foundation

enum Stage: String, Codable, CaseIterable, Identifiable, Hashable {
    case draft = "Draft", ready = "Ready", listed = "Listed", sold = "Sold"
    var id: String { rawValue }
}

struct Listing: Identifiable, Codable, Equatable {
    var id = UUID()
    var created = Date()
    var updated = Date()
    var name = ""
    var brand = ""
    var category = ""
    var size = ""
    var condition = ""
    var measurements = ""
    var flaws = ""
    var details = ""
    var location = ""
    var price = ""
    var cost = ""
    var stage: Stage = .draft
    var photos: [Data] = []
    var displayTitle: String {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? "Untitled item" : clean
    }
    var preparedTitle: String {
        [brand, name, size.isEmpty ? "" : "Size " + size]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }.joined(separator: " ")
    }
    var checklist: [ChecklistEntry] {
        [
            ChecklistEntry(label: "Item name", done: !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
            ChecklistEntry(label: "Real item photo", done: !photos.isEmpty),
            ChecklistEntry(label: "Condition", done: !condition.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
            ChecklistEntry(label: "Asking price", done: (Decimal(string: price, locale: Locale(identifier: "en_US_POSIX")) ?? 0) > 0),
            ChecklistEntry(label: "Flaws checked", done: !flaws.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        ]
    }
    var completeCount: Int { checklist.filter(\.done).count }
    var listingText: String {
        let fields = [("Brand", brand), ("Category", category), ("Tagged size", size), ("Condition", condition), ("Measurements", measurements), ("Flaws", flaws), ("Details", details)]
        return ([preparedTitle] + fields.compactMap { label, value in
            let clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return clean.isEmpty ? nil : "\(label): \(clean)"
        }).filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}
struct ChecklistEntry: Identifiable {
    var label: String
    var done: Bool
    var id: String { label }
}

enum ListingExport {
    static func csvCell(_ raw: String) -> String {
        // Avoid spreadsheet formulas when exporting user-entered strings.
        let first = raw.trimmingCharacters(in: .whitespacesAndNewlines).first
        let safe = first.map { "=+-@".contains($0) } == true ? "'" + raw : raw
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
    static func csv(_ listings: [Listing]) -> String {
        let header = ["ID","Item","Brand","Category","Tagged size","Condition","Measurements","Flaws","Details","Storage location","Asking price","Acquisition cost","Status","Photo count","Created","Updated"]
        let date = ISO8601DateFormatter()
        let rows = listings.map { item in
            [item.id.uuidString,item.name,item.brand,item.category,item.size,item.condition,item.measurements,item.flaws,item.details,item.location,item.price,item.cost,item.stage.rawValue,String(item.photos.count),date.string(from:item.created),date.string(from:item.updated)]
        }
        return ([header] + rows).map { $0.map(csvCell).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }
    static func makeFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }
    static func listingFiles(_ listing: Listing) throws -> [URL] {
        let folder = try makeFolder()
        let text = folder.appendingPathComponent("Listing.txt")
        try listing.listingText.write(to: text, atomically: true, encoding: .utf8)
        var urls = [text]
        for (index, data) in listing.photos.enumerated() {
            let file = folder.appendingPathComponent(String(format:"%02d.jpg", index + 1))
            try data.write(to: file, options: .atomic)
            urls.append(file)
        }
        return urls
    }
    static func csvFile(_ listings: [Listing]) throws -> URL {
        let url = try makeFolder().appendingPathComponent("ListBatch-inventory.csv")
        try csv(listings).write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
