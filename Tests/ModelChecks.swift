import Foundation

@main struct ModelChecks {
    static func main() throws {
        var item = Listing()
        precondition(item.completeCount == 0)
        precondition(item.displayTitle == "Untitled item")
        item.name = "Graphic flare pants"
        item.brand = "NGOrder"
        item.size = "8"
        item.flaws = "None found"
        item.condition = "Good"
        item.price = "25.00"
        item.location = "Private bin 4"
        item.cost = "5.00"
        item.photos = [Data([0xff,0xd8,0xff,0xd9])]
        precondition(item.completeCount == 5)
        precondition(item.preparedTitle == "NGOrder Graphic flare pants Size 8")
        precondition(item.listingText.contains("Tagged size: 8"))
        precondition(!item.listingText.contains("Private bin 4"))
        precondition(!item.listingText.contains("5.00"))
        let serialized = try JSONEncoder().encode(item)
        let restored = try JSONDecoder().decode(Listing.self, from: serialized)
        precondition(restored == item)
        precondition(ListingExport.csvCell("a,\"b") == "\"a,\"\"b\"")
        precondition(ListingExport.csvCell("=2+2") == "\"'=2+2\"")
        let csv = ListingExport.csv([item])
        precondition(csv.contains("Private bin 4") && csv.contains("25.00"))
        let urls = try ListingExport.listingFiles(item)
        precondition(urls.count == 2)
        let content = try String(contentsOf: urls[0], encoding: .utf8)
        precondition(content == item.listingText)
        let image = try Data(contentsOf: urls[1])
        precondition(image == item.photos[0])
        try FileManager.default.removeItem(at: urls[0].deletingLastPathComponent())
        print("PASS: model, readiness, copy, persistence round-trip, CSV escaping, and export files")
    }
}
