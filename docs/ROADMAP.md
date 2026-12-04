# Roadmap

Tags: [BUILD] Build & Install · [ENGINE] Photos & Scan Engine · [UI] App UI · [PRIV] Privacy & QA (see `ROLES.md`).
Tick tasks as they're done. Don't start a stage until the previous stage's exit check passes.

## Stage 0: Feasibility (riskiest first)
- [ ] [BUILD] Create the GitHub repo + `project.yml` + an empty SwiftUI app
- [ ] [BUILD] CI: build an **unsigned** `.ipa` on a macOS runner (`CODE_SIGNING_ALLOWED=NO`) and upload it as a downloadable artifact
- [ ] [BUILD] Create the separate signing Apple ID. Install iTunes + iCloud (from apple.com) and Sideloadly on Windows
- [ ] [BUILD] First install on the iPhone with Sideloadly. Turn on Developer Mode and Trust. Fix any gaps in `docs/INSTALL.md`
- [ ] [BUILD] Do one re-sign after a rebuild and confirm saved app data survives
- [ ] [PRIV] `scripts/privacy-check.sh` + `PrivacyInfo.xcprivacy`, run in CI
- [ ] [ENGINE] Spike: request Photos access and print the asset count on screen
- [ ] [ENGINE] Spike: measure 20 assets with method A and method B (see ARCHITECTURE). Compare speed and results
- [ ] [PRIV] Airplane Mode test: iCloud-only items come back as "Not on device"

**Exit:** the app opens on the real iPhone, shows measured sizes, and App Privacy Report shows no network use.

## Stage 1: Read-only core (v1)
- [ ] [ENGINE] `LibraryItem` model + `ResourceMeasurementService` + unit tests
- [ ] [ENGINE] `ScanCoordinator`: progress, pause, cancel, limited concurrency
- [ ] [UI] Permission screen (full vs limited, explained in plain words)
- [ ] [UI] Largest-first list + item detail with resource breakdown
- [ ] [ENGINE] `ScanCache` (protected, excluded from backup)
- [ ] [UI] Settings: "What PhotoScope stores" + Clear all data
- [ ] [PRIV] Test plan run on a library of 1k+ items

## Stage 2: Library insights
- [ ] [UI] Filters: type, date, duration, resolution
- [ ] [UI] Overview screen with a breakdown by category
- [ ] [ENGINE] Detect screenshots, screen recordings, RAW, bursts

## Stage 3: Smart grouping (on-device, no auto-select)
- [ ] [ENGINE] Exact duplicates (CryptoKit hash of local bytes, kept in memory only)
- [ ] [ENGINE] Similar photos (Vision feature prints, kept in memory only)
- [ ] [UI] Group review screens

## Stage 4: Controlled cleanup
- [ ] [UI] Select → review → iOS confirmation → result report. Explain "Recently Deleted"

## Stage 5: Polish
- [ ] Performance, accessibility, final privacy audit, decide whether to publish
