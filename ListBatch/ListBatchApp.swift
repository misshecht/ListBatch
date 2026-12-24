import SwiftUI
import PhotosUI
import UIKit
import ImageIO

private let accent = Color(red: 0.03, green: 0.48, blue: 0.41)

@main @MainActor struct ListBatchApp: App {
    @StateObject private var store = ListingStore()
    var body: some Scene {
        WindowGroup {
            HomeView().environmentObject(store).tint(accent)
        }
    }
}

private struct SharePayload: Identifiable {
    let id = UUID()
    let files: [URL]
}
private struct ShareSheet: UIViewControllerRepresentable {
    let files: [URL]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: files, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

struct HomeView: View {
    @EnvironmentObject private var store: ListingStore
    @State private var query = ""
    @State private var filter: Stage?
    @State private var editing: Listing?
    @State private var share: SharePayload?
    @State private var error: String?
    @State private var showingHelp = false
    private var shown: [Listing] {
        store.listings.filter { item in
            (filter == nil || item.stage == filter) &&
            (query.isEmpty || [item.name,item.brand,item.location,item.category,item.size].contains { $0.localizedCaseInsensitiveContains(query) })
        }
    }
    private var ready: Int { store.listings.filter { $0.stage == .ready }.count }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Less clutter. More listings.").font(.title2.bold())
                        Text("Keep real photos, details and your next move together.").font(.subheadline).foregroundStyle(.secondary)
                        HStack(spacing: 12) {
                            stat("Items", store.listings.count)
                            stat("Ready", ready)
                            stat("Sold", store.listings.filter { $0.stage == .sold }.count)
                        }
                        Button { editing = Listing() } label: {
                            Label("New item", systemImage: "plus").font(.headline)
                                .frame(maxWidth: .infinity).padding(.vertical, 5)
                        }.buttonStyle(.borderedProminent)
                    }.padding(.vertical, 8)
                }
                if let warning = store.loadWarning {
                    Section { Label(warning, systemImage: "exclamationmark.triangle").foregroundStyle(.orange) }
                }
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach([Stage?.none] + Stage.allCases.map(Optional.some), id: \.self) { value in
                                Button { filter = value } label: {
                                    Text(value?.rawValue ?? "All")
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14).padding(.vertical, 9)
                                        .background(filter == value ? accent : Color.secondary.opacity(0.13), in: Capsule())
                                        .foregroundStyle(filter == value ? Color.white : Color.primary)
                                }.buttonStyle(.plain).accessibilityAddTraits(filter == value ? .isSelected : [])
                            }
                        }
                    }
                }
                Section("Your queue") {
                    if shown.isEmpty {
                        ContentUnavailableView(store.listings.isEmpty ? "Start with one item" : "No matching items", systemImage: "tray", description: Text(store.listings.isEmpty ? "Add photos and fill in what you know. Finish the listing when you're ready." : "Try another filter or search."))
                    }
                    ForEach(shown) { item in
                        Button { editing = item } label: { ListingRow(item: item) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("ListBatch")
            .searchable(text: $query, prompt: "Search items or storage location")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingHelp = true } label: { Image(systemName: "info.circle") }.accessibilityLabel("About ListBatch")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { do { share = SharePayload(files: [try ListingExport.csvFile(store.listings)]) } catch { self.error = error.localizedDescription } } label: {
                            Label("Export all to CSV", systemImage: "square.and.arrow.up")
                        }.disabled(store.listings.isEmpty)
                        Button { editing = Listing() } label: { Label("New item", systemImage: "plus") }
                    } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Actions")
                }
            }
            .sheet(item: $editing) { item in EditorView(item: item).environmentObject(store) }
            .sheet(item: $share) { ShareSheet(files: $0.files) }
            .sheet(isPresented: $showingHelp) {
                NavigationStack {
                    List {
                        Section("How it works") {
                            Text("1. Capture or select real item photos.").padding(.vertical, 3)
                            Text("2. Add the label, condition, flaws and measurements you verified.")
                            Text("3. Copy the title and description or share the photos. Create the listing in your marketplace yourself.")
                            Text("4. Update the status as items move from draft to sold.")
                        }
                        Section("Privacy") {
                            Text("ListBatch stores your drafts and selected photo copies on this device. No accounts, ads, analytics or remote AI. Your device backups may include this data. Sharing sends only what you choose.")
                            Text("Photos are resized and re-encoded for listing preparation. Keep your originals for evidence. The app never estimates size, condition or price from photos.")
                        }
                        Section("Export") { Text("CSV exports all item details, not the photos. To save photos separately, open an item and choose Share listing kit. Save and export before deleting the app.") }
                    }.navigationTitle("About").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showingHelp = false } } }
                }
            }
            .alert("Couldn't finish", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("OK", role: .cancel) { error = nil }
            } message: { Text(error ?? "") }
        }
    }
    private func stat(_ label: String, _ number: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(number)").font(.title.bold().monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct ListingRow: View {
    let item: Listing
    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let data = item.photos.first, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "photo.on.rectangle").font(.title2).foregroundStyle(.secondary)
                }
            }.frame(width: 62, height: 62).background(.quaternary).clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayTitle).font(.headline).lineLimit(2)
                Text([item.brand, item.location].filter { !$0.isEmpty }.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                HStack {
                    Text(item.stage.rawValue).font(.caption.weight(.semibold)).foregroundStyle(accent)
                    Text("\(item.completeCount)/\(item.checklist.count) checks").font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if !item.price.isEmpty { Text("$" + item.price).font(.subheadline.bold()).lineLimit(1) }
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }.padding(.vertical, 4)
    }
}

struct EditorView: View {
    @EnvironmentObject private var store: ListingStore
    @Environment(\.dismiss) private var dismiss
    @State private var item: Listing
    private let original: Listing
    @State private var selected: [PhotosPickerItem] = []
    @State private var importing = false
    @State private var error: String?
    @State private var confirmDelete = false
    @State private var confirmDiscard = false
    @State private var share: SharePayload?
    @State private var copied: String?
    @State private var showingCamera = false
    @State private var photoPreview: PhotoPreview?

    init(item: Listing) {
        self.original = item
        _item = State(initialValue: item)
    }
    private var existing: Bool { store.listings.contains { $0.id == item.id } }
    private var changed: Bool { item != original }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Listing readiness").font(.headline)
                            Text("\(item.completeCount) of \(item.checklist.count) checks").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(item.stage.rawValue).font(.caption.bold()).padding(8).background(accent.opacity(0.12), in: Capsule())
                    }
                    ProgressView(value: Double(item.completeCount), total: Double(item.checklist.count)).tint(accent)
                    ForEach(item.checklist) { check in
                        Label(check.label, systemImage: check.done ? "checkmark.circle.fill" : "circle")
                            .font(.subheadline).foregroundStyle(check.done ? accent : .secondary)
                    }
                }
                Section("Real item photos · \(item.photos.count)/8") {
                    if !item.photos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .top, spacing: 12) {
                                ForEach(Array(item.photos.enumerated()), id: \.offset) { index, data in
                                    VStack(spacing: 5) {
                                        Button { photoPreview = PhotoPreview(data: data) } label: {
                                            if let img = UIImage(data: data) {
                                                Image(uiImage: img).resizable().scaledToFill().frame(width: 116, height: 140).clipShape(RoundedRectangle(cornerRadius: 10))
                                            }
                                        }.buttonStyle(.plain).accessibilityLabel("View photo \(index + 1)")
                                        Text(index == 0 ? "Cover" : "Photo \(index+1)").font(.caption)
                                        HStack {
                                            Button { item.photos.swapAt(index, index-1) } label: { Image(systemName: "chevron.left") }.disabled(index == 0).accessibilityLabel("Move photo left")
                                            Button(role: .destructive) { item.photos.remove(at: index) } label: { Image(systemName: "trash") }.accessibilityLabel("Remove photo")
                                            Button { item.photos.swapAt(index, index+1) } label: { Image(systemName: "chevron.right") }.disabled(index == item.photos.count-1).accessibilityLabel("Move photo right")
                                        }.buttonStyle(.borderless)
                                    }
                                }
                            }.padding(.vertical, 4)
                        }
                    }
                    if item.photos.count < 8 {
                        PhotosPicker(selection: $selected, maxSelectionCount: 8 - item.photos.count, matching: .images) {
                            Label("Add from Photos", systemImage: "photo.badge.plus")
                        }.disabled(importing)
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            Button { showingCamera = true } label: { Label("Take photo", systemImage: "camera") }.disabled(importing)
                        }
                    }
                    if importing { ProgressView("Importing photos…") }
                    Text("Use your real full-item, label and flaw photos. Reorder the cover first.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Listing details") {
                    TextField("Item name", text: $item.name)
                    TextField("Brand", text: $item.brand)
                    TextField("Category", text: $item.category)
                    TextField("Tagged size (not estimated)", text: $item.size)
                    TextField("Condition", text: $item.condition)
                    TextField("Measurements, with units", text: $item.measurements, axis: .vertical).lineLimit(2...4)
                    TextField("Flaws or none found", text: $item.flaws, axis: .vertical).lineLimit(2...4)
                    TextField("Other details", text: $item.details, axis: .vertical).lineLimit(2...5)
                }
                Section("Price and organization (USD)") {
                    TextField("Asking price", text: $item.price).keyboardType(.decimalPad)
                    TextField("Acquisition cost", text: $item.cost).keyboardType(.decimalPad)
                    TextField("Storage location / bin", text: $item.location)
                    Picker("Status", selection: $item.stage) { ForEach(Stage.allCases) { Text($0.rawValue).tag($0) } }
                }
                Section("Ready to list?") {
                    if !item.preparedTitle.isEmpty {
                        Text(item.preparedTitle).font(.headline).textSelection(.enabled)
                    }
                    Button { UIPasteboard.general.string = item.preparedTitle; copied = "Title copied" } label: { Label("Copy title", systemImage: "doc.on.doc") }.disabled(item.preparedTitle.isEmpty)
                    Button { UIPasteboard.general.string = item.listingText; copied = "Description copied" } label: { Label("Copy description", systemImage: "text.alignleft") }.disabled(item.listingText.isEmpty)
                    Button { do { share = SharePayload(files: try ListingExport.listingFiles(item)) } catch { self.error = error.localizedDescription } } label: {
                        Label("Share listing kit", systemImage: "square.and.arrow.up")
                    }.disabled(importing || (item.listingText.isEmpty && item.photos.isEmpty))
                    if let copied { Text(copied).font(.caption).foregroundStyle(accent) }
                    Text("Review the copy and photos, then post on your marketplace. ListBatch doesn't publish listings.").font(.caption).foregroundStyle(.secondary)
                }
                if existing {
                    Section { Button("Delete item", role: .destructive) { confirmDelete = true } }
                }
            }
            .navigationTitle(existing ? item.displayTitle : "New item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { if changed { confirmDiscard = true } else { dismiss() } }.disabled(importing)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        do { try validate(); try store.save(item); dismiss() }
                        catch { self.error = error.localizedDescription }
                    }.fontWeight(.semibold).disabled(importing)
                }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } }
            }
            .interactiveDismissDisabled(changed || importing)
            .onChange(of: selected) { _, picks in
                guard !picks.isEmpty else { return }
                importing = true
                Task {
                    var failed = 0
                    for pick in picks where item.photos.count < 8 {
                        do {
                            guard let data = try await pick.loadTransferable(type: Data.self),
                                  let jpeg = ListingPhoto.from(data) else { failed += 1; continue }
                            item.photos.append(jpeg)
                        } catch { failed += 1 }
                    }
                    selected = []
                    importing = false
                    if failed > 0 { error = "\(failed) photo(s) could not be imported." }
                }
            }
            .sheet(item: $share) { ShareSheet(files: $0.files) }
            .sheet(isPresented: $showingCamera) {
                CameraView { image in
                    showingCamera = false
                    if let image, item.photos.count < 8 {
                        if let data = ListingPhoto.from(image) { item.photos.append(data) }
                        else { error = "The photo could not be saved." }
                    }
                }.ignoresSafeArea()
            }
            .sheet(item: $photoPreview) { preview in
                NavigationStack {
                    Group {
                        if let image = UIImage(data: preview.data) { Image(uiImage: image).resizable().scaledToFit().padding() }
                    }.toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { photoPreview = nil } } }
                }
            }
            .confirmationDialog("Discard unsaved changes?", isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) {}
            }
            .confirmationDialog("Delete this item and its saved photo copies?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete item", role: .destructive) {
                    do { try store.delete(item); dismiss() } catch { self.error = error.localizedDescription }
                }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Check this item", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("OK", role: .cancel) { error = nil }
            } message: { Text(error ?? "") }
        }
    }
    private func validate() throws {
        for value in [item.price, item.cost] where !value.isEmpty {
            // Accept typical decimal keyboard separators; stored format is USD.
            let normalized = value.replacingOccurrences(of: ",", with: ".")
            guard normalized.range(of: #"^\d+(\.\d{1,2})?$"#, options: .regularExpression) != nil,
                  let number = Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX")),
                  number >= 0, number <= 99999999 else {
                throw ValidationError.invalidPrice
            }
        }
        item.price = item.price.replacingOccurrences(of: ",", with: ".")
        item.cost = item.cost.replacingOccurrences(of: ",", with: ".")
    }
    private enum ValidationError: LocalizedError {
        case invalidPrice
        var errorDescription: String? { "Use a nonnegative dollar amount with at most two decimal places." }
    }
}

private struct PhotoPreview: Identifiable { let id = UUID(); let data: Data }
private enum ListingPhoto {
    static func from(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 1800
              ] as CFDictionary) else { return nil }
        return UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.86)
    }
    static func from(_ image: UIImage) -> Data? {
        let longest = max(image.size.width, image.size.height)
        guard longest > 0 else { return nil }
        let scale = min(1, 1800 / longest)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let result = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return result.jpegData(compressionQuality: 0.86)
    }
}
private struct CameraView: UIViewControllerRepresentable {
    let onFinish: (UIImage?) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onFinish: (UIImage?) -> Void
        init(onFinish: @escaping (UIImage?) -> Void) { self.onFinish = onFinish }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onFinish(nil) }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onFinish(info[.originalImage] as? UIImage)
        }
    }
}
