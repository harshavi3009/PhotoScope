# Privacy rules (non-negotiable)

Changing any rule here needs **both** teammates to agree, and the change goes in `DECISIONS.md`.

## The app must NOT
1. Contain networking code: no `URLSession`, `Network`, `WebKit`, `SFSafariViewController`, sockets.
2. Use any third-party package (Swift Package Manager / CocoaPods). Apple frameworks only.
3. Include analytics, ads, crash reporters or telemetry.
4. Download from iCloud. Every `PHAssetResourceRequestOptions` and `PHImageRequestOptions` sets `isNetworkAccessAllowed = false` **explicitly**.
5. Read or show photo **location**, faces or people data (not needed for v1).
6. Store pixels, thumbnails or file contents on disk.
7. Log asset IDs, filenames or metadata. If you must log, use `Logger` with `privacy: .private`.
8. Delete anything without: user selection → review screen → the iOS system confirmation.
9. Ask for any permission other than Photos.
10. Put Apple ID emails, passwords or signing certificates in the repo or CI. Signing happens only on the laptop, in Sideloadly.
11. **The repo is public.** Never commit or post (in code, issues or PRs) real photos, screenshots of anyone's library, phone numbers or other personal info. Use made-up sample data.

## What the app MAY store (local cache only)
Asset local ID, byte counts, measurement status, media type, date, duration and dimensions. Nothing else.
- Saved in Application Support with `FileProtectionType.complete`.
- Marked `isExcludedFromBackup = true`.
- Shown in full on the "What PhotoScope stores" screen. Erased by **Clear all data**.

## How we verify (no Mac needed)
| Check | How |
|---|---|
| No network code | CI script `scripts/privacy-check.sh` fails the build on banned APIs or any package dependency |
| No network traffic | iPhone: Settings → Privacy & Security → **App Privacy Report**. PhotoScope must show zero network activity |
| Offline scan | Run a full scan in Airplane Mode. iCloud-only items must show "Not on device" |
| Privacy manifest | `PrivacyInfo.xcprivacy`: tracking = false, no collected data types |
| Stored data | "What PhotoScope stores" screen matches the rule above |

Note: we can promise what **our app** does. We cannot promise what iOS itself does in the background.
