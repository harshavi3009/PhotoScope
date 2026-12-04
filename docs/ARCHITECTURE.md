# Architecture

## Stack
- **SwiftUI** + **Observation** (`@Observable`), **iOS 17+** (iPhone 15 target)
- **PhotoKit** (`PHPhotoLibrary`, `PHAsset`, `PHAssetResource`, `PHAssetResourceManager`, `PHCachingImageManager`)
- **XcodeGen**: the project is defined in a text file, `project.yml`, so it can be edited without a Mac
- **GitHub Actions** macOS runner: build, unit tests and the privacy check
- Zero third-party dependencies

## Components
| Component | Job |
|---|---|
| `LibraryAccessService` | Permission status (full/limited), fetch assets, watch library changes |
| `ResourceMeasurementService` | For each asset: list resources, count bytes with `networkAccessAllowed = false`, return a size and a status |
| `ScanCoordinator` | Runs the scan with limited concurrency (e.g. 4 at a time); progress, pause, cancel, resume |
| `LibraryItem` (model) | id, mediaType, subtypes, date, duration, pixel size, resources[], totalBytes, status |
| `ResultsStore` | Sort, filter and group for the UI |
| `ScanCache` | Codable JSON file, protected and excluded from backup; load, save, clear |

## Measuring size (decided in Stage 0)
- **A. Documented:** stream bytes with `PHAssetResourceManager.requestData` and add up chunk sizes. Accurate but slow for big videos.
- **B. Fast:** `PHAssetResource` value for key `"fileSize"`. Undocumented, so it could break.
- Plan: test both in Stage 0. Likely use B for a quick first pass, then A to confirm.

## Folder layout
```
project.yml       App settings incl. Info.plist keys (INFOPLIST_KEY_...); no separate Info.plist
PhotoScope/
  App/            PhotoScopeApp.swift, PrivacyInfo.xcprivacy
  Models/         LibraryItem.swift
  Services/       LibraryAccessService, ResourceMeasurementService, ScanCoordinator
  Storage/        ScanCache.swift
  Features/       Overview/, Largest/, Filters/, Detail/, Settings/
                  Spike/ (Stage 0 test screen, deleted in Stage 1)
PhotoScopeTests/
scripts/privacy-check.sh  (+ privacy-check-fixtures/: bad example the checker must catch)
.github/workflows/ci.yml
```
