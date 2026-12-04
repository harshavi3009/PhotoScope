# Decisions

Status: ✅ decided · 🟡 proposed (confirm as a team) · ❓ open

| # | Topic | Decision | Status |
|---|---|---|---|
| 1 | Platform | Native SwiftUI + PhotoKit, iOS 17+ | 🟡 |
| 2 | v1 scope | Read-only analyser. Deletion only in Stage 4 | 🟡 |
| 3 | "Size" | Media size = sum of local resource bytes, with a breakdown; never called "space freed" | 🟡 |
| 4 | iCloud items | Shown as "Not on device". No downloads. No online scan in v1 | 🟡 |
| 5 | Permissions | Photos only; full and limited access both supported | 🟡 |
| 6 | Storage | Small JSON cache (IDs, sizes, status) + Clear all data. No thumbnails | 🟡 |
| 7 | Dependencies | Zero third-party packages | 🟡 |
| 8 | Project file | XcodeGen `project.yml` (editable without a Mac) | 🟡 |
| 9 | Measuring method | A (stream bytes) vs B (`fileSize` key). Pick after the Stage 0 spike | ❓ |
| 10 | Repo visibility | **Public** GitHub repo: free, unlimited macOS CI, and anyone can check the privacy claims. Link to be added here once it's shared | ✅ |
| 11 | Installing on iPhone | **Free Apple ID signing** with Sideloadly on Windows (AltStore as backup). Re-sign every 7 days; max 3 sideloaded apps. Steps in `INSTALL.md` | ✅ |
| 11a | Signing account | A separate free Apple ID, made at account.apple.com in a laptop browser, used **only** in Sideloadly. Never signed in on the iPhone. Main Apple ID is never used for signing | ✅ |
| 11b | Bundle ID | Fixed forever: `com.photoscope.app`. Changing it = a "new app" that uses another slot and loses data | 🟡 |
| 11c | Paid $99/yr program | Not now. Revisit only if we publish or want TestFlight (Stage 5) | ✅ |
| 12 | Whose iPhone is the test device | Decide who tests and who re-signs every 7 days. **Must be decided before the first install (Stage 0)** | ❓ |
| 13 | Publish? | Personal use first. Revisit at Stage 5 | 🟡 |

## Log
- 2026-12-04: Docs created from the PhotoScope planning brief. All 🟡 items wait for team confirmation.
- 2026-12-04: Chose the free Apple ID + Sideloadly install route (#11). No paid program for now.
- 2026-12-04: Confirmed a separate signing Apple ID (#11a).
- 2026-12-04: Repo will be public (#10). Test device still open (#12).
