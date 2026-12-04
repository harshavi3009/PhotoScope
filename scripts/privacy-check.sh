#!/usr/bin/env bash
# Privacy check: fails the build if code breaks a rule in docs/PRIVACY.md.
# Usage: scripts/privacy-check.sh [repo-root]   (default: current folder)
# Whole-line // comments are ignored. This catches common mistakes; PR review still matters.
set -u
ROOT="${1:-.}"
SRC=()
for d in "$ROOT/PhotoScope" "$ROOT/PhotoScopeTests"; do [ -d "$d" ] && SRC+=("$d"); done
FAIL=0

fail() { echo "FAIL: $1"; FAIL=1; }

# Print matching Swift lines (file:line:code), skipping whole-line comments.
search() {
  [ ${#SRC[@]} -eq 0 ] && return
  grep -rnE --include='*.swift' "$1" "${SRC[@]}" | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//'
}

check() { # check "<regex>" "<message>"
  local hits; hits=$(search "$1")
  if [ -n "$hits" ]; then fail "$2"; echo "$hits" | sed 's/^/    /'; fi
}

# Rule 1: no networking code
check 'import[[:space:]]+(Network|WebKit|SafariServices|CFNetwork)([^A-Za-z]|$)' "Rule 1: networking framework imported"
check '(URLSession|URLRequest|NSURLConnection|NWConnection|NWPathMonitor|WKWebView|SFSafariViewController|CFSocket|CFStream|getStreamsToHost)' "Rule 1: networking API used"
check 'https?://' "Rule 1: web address in code"

# Rule 2: no third-party packages
if grep -qE '^packages:' "$ROOT/project.yml" 2>/dev/null; then fail "Rule 2: project.yml declares packages"; fi
found=$(find "$ROOT" -path "$ROOT/.git" -prune -o \( -name Package.swift -o -name Package.resolved -o -name Podfile -o -name Podfile.lock -o -name Cartfile \) -print)
[ -n "$found" ] && fail "Rule 2: package manager file found: $found"

# Rule 3: no analytics, ads, crash reporters, tracking
check 'import[[:space:]]+(Firebase|Sentry|Crashlytics|Mixpanel|Amplitude|Segment|GoogleMobileAds|AdSupport|AppTrackingTransparency)' "Rule 3: analytics/ads/tracking SDK imported"
check 'ASIdentifierManager' "Rule 3: advertising ID used"

# Rule 4: never download from iCloud; every request options object sets isNetworkAccessAllowed = false
check 'isNetworkAccessAllowed[[:space:]]*=[[:space:]]*true' "Rule 4: isNetworkAccessAllowed = true"
OPTS='PH(AssetResource|Image|Video|LivePhoto)RequestOptions\(\)'
if [ ${#SRC[@]} -gt 0 ]; then
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    made=$(grep -cE "$OPTS" "$f"); safe=$(grep -cE 'isNetworkAccessAllowed[[:space:]]*=[[:space:]]*false' "$f")
    [ "$safe" -lt "$made" ] && fail "Rule 4: $f creates $made request option(s) but sets isNetworkAccessAllowed = false only $safe time(s)"
  done <<< "$(grep -rlE --include='*.swift' "$OPTS" "${SRC[@]}")"
fi

# Rule 5: no location, faces or people
check 'import[[:space:]]+(CoreLocation|MapKit|Contacts)([^A-Za-z]|$)' "Rule 5: location/contacts framework imported"
check '\.location([^A-Za-z0-9_]|$)' "Rule 5: photo location read"
check '(VNDetectFace|VNFaceObservation|CIDetectorTypeFace)' "Rule 5: face detection used"

# Rule 7: no plain-text logging of IDs, filenames or metadata
check '(^|[^A-Za-z0-9_.])(print|debugPrint|dump|NSLog)\(' "Rule 7: print/NSLog used (use Logger with privacy: .private)"
hits=$(search '(localIdentifier|originalFilename)' | grep -E '(Logger|logger|os_log)' | grep -vE 'privacy:[[:space:]]*\.private')
[ -n "$hits" ] && { fail "Rule 7: asset ID/filename logged without privacy: .private"; echo "$hits" | sed 's/^/    /'; }

# Rule 8: deletion only in Stage 4 (relax this check when Stage 4 starts)
check '(deleteAssets|PHAssetChangeRequest)' "Rule 8: deletion code before Stage 4"

# Rule 9: Photos is the only permission
perms=$(grep -hoE 'NS[A-Za-z]+UsageDescription' "$ROOT/project.yml" 2>/dev/null | grep -vx 'NSPhotoLibraryUsageDescription' | sort -u)
[ -n "$perms" ] && fail "Rule 9: extra permission requested: $(echo $perms)"

if [ "$FAIL" -ne 0 ]; then echo "Privacy check FAILED. See docs/PRIVACY.md."; exit 1; fi
echo "Privacy check passed."
