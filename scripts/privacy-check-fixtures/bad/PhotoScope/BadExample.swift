// TEST FIXTURE ONLY. Not part of the app (it is outside PhotoScope/ at the repo root).
// CI runs privacy-check.sh on this folder and expects it to FAIL,
// which proves the checker actually catches broken rules.
import Photos

func badExample(asset: PHAsset) {
    let session = URLSession.shared
    let options = PHAssetResourceRequestOptions()
    print(asset.localIdentifier)
    _ = (session, options, asset.location)
}
