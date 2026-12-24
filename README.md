# ListBatch — version 1.0 source project

**Working name:** ListBatch. A native, offline iPhone app for people who have more items to sell than time to photograph, organize and list them. It prepares honest listing kits without marketplace login, AI or subscription costs.

## Open and run on a Mac
1. Unzip the entire folder and open `ListBatch.xcodeproj`.
2. Use a current version of Xcode supported for App Store uploads. Run on an iPhone simulator with iOS 17 or newer; no signing should be needed for a simulator.
3. Select the ListBatch target → Signing & Capabilities. Choose your own Apple Developer team, keep automatic signing, and change `com.hechtictech.listbatch` if the bundle ID is unavailable or you want another identifier.
4. Connect your iPhone, choose it as the destination, enable Developer Mode if prompted, and Run. Try actual photo capture and sharing.
5. Run `bash Tests/run-model-checks.sh` in Terminal from this folder. See the manual release test matrix in Release/QA.md.

This is a complete source project, not a signed build. It was packaged and structurally checked on a Linux computer without Xcode or the Swift compiler. **No compilation, simulator, real-device test, archive, name reservation or App Store submission has been performed.** The next milestone is the first successful Xcode build. Fix any compiler diagnostics before making an archive.

## Features
- Local item queue with searchable names, brand, category, size and bin/location; all, draft, ready, listed and sold filters.
- Camera or photo-library import (up to eight photos per item), full-size preview and ordering. Resized JPEG copies preserve appearance without generative edits; keep originals.
- Verified details: brand, tagged size, condition, actual measurements, flaws, other notes, asking price and cost (USD), private storage location.
- Check progress, copy a template-built title and description, or share the prepared text plus ordered image files from a system share sheet.
- Export a spreadsheet-friendly CSV containing all items (the CSV does not include image data).
- Save locally; no account, server, marketplace integration, location access, ads, analytics or AI API.
- Explicit save, cancel/discard and delete confirmation. The Ready/List/Sold status is manually set, not connected to an external marketplace.

## Files
- ListBatch.xcodeproj — open this project directly.
- ListBatch/ — native SwiftUI source, image asset, local store, privacy manifest.
- Tests/ — executable checks for model / CSV / round-trip / export.
- Release/ — App Store draft metadata, QA checklist, launch plan, privacy and support page drafts.

## Important before release
Check working name and bundle ID availability. Do not claim affiliation with any marketplace. Complete privacy answers based on the **final** binary. Host and test the public support and privacy pages with your actual monitored contact email. Capture App Store screenshots from the built app, not mockups. Complete the Paid Apps Agreement, tax/banking setup, and App Store Connect release checklist. Recheck Apple's current SDK requirement at https://developer.apple.com/app-store/submitting/ .
