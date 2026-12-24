# Release test checklist
Run all checks on the Mac before submission. Mark pass only after observing the result.

- [ ] Open project, confirm ListBatch scheme, clean build on current Xcode and an iOS 17+ simulator.
- [ ] Launch without network; empty queue is readable and new item button works.
- [ ] Create/save an item; close/relaunch app; verify text, status, photo order and data persist.
- [ ] Edit and save; cancel changes; discard dialog; deleting a saved item removes it from list, canceled delete preserves it.
- [ ] Import one and multiple photos; test eight-photo max, reorder, preview and removal. Test cancellation, HEIC, rotated images and low storage.
- [ ] Real iPhone: camera permission allow/deny, capture, cancel, and import.
- [ ] Verify dollar input validation (blank, 0, decimal, comma decimal, negative, invalid). Test large/long text.
- [ ] Copy listing title and description; check pasted result. Confirm private storage bin and cost are not copied. Verify no inferred facts appear.
- [ ] Share photos/text to Files/AirDrop; verify actual files open, ordered names, metadata not unnecessarily retained. Export all CSV; verify quotes, commas, multiline notes, formula-like strings and values, import in Numbers/Excel.
- [ ] Search and filters on multiple items; status changes and count summary.
- [ ] Rotate phone; test light/dark, large text, VoiceOver, small-screen and large-screen devices.
- [ ] Stress test 100 items with photos, observe responsiveness/storage, ensure no silent data loss. Document limitations before wider release.
- [ ] Run Tests/run-model-checks.sh using macOS Swift compiler.
- [ ] Archive under your Apple team. Validate archive, review privacy report, internal TestFlight or direct device smoke test.
- [ ] Verify name availability, real support email and publicly accessible policy/support URLs. Screenshot actual tested app.
- [ ] Submit only when all blocking checks are resolved.

Cloud validation performed: source file/project structure, XML/JSON assets, icon dimensions, and package integrity checks. Actual iOS build and execution are not verified.
