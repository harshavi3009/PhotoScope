# Installing PhotoScope on the iPhone (Windows, free)

Route: GitHub Actions builds an unsigned `.ipa` → Sideloadly signs it with a free Apple ID → installs it over USB.
_Draft: verify and fix these steps during Stage 0._

## Limits of the free route
- The signature expires every **7 days**. Re-sign before then, or the app won't open.
- Max **3 sideloaded apps** per Apple ID.
- No iCloud, push or other paid-only features. PhotoScope doesn't need any of them.

## One-time setup
1. Create a **separate Apple ID** used only for signing (decision 11a):
   - In the laptop browser, go to `account.apple.com` (check the address) → **Create Your Apple Account**.
   - Use a **different email** from your main Apple ID. Save the password somewhere safe.
   - **Never sign in to it on the iPhone.** It's only typed into Sideloadly.
2. Install **iTunes** and **iCloud** from apple.com, *not* the Microsoft Store versions.
3. Install **Sideloadly** from its official site only.
4. Plug in the iPhone and tap **Trust This Computer**.

## Install a build
1. GitHub → repo → **Actions** → latest green run → download the `PhotoScope-ipa` artifact → unzip to get `PhotoScope.ipa`.
2. Open Sideloadly. Select the iPhone and type the **signing** Apple ID.
3. Drag `PhotoScope.ipa` in → **Start** → enter the password (and the 2FA code, if asked).
4. First time only, on the iPhone:
   - Settings → Privacy & Security → **Developer Mode** → On (the phone restarts).
   - Settings → General → **VPN & Device Management** → the signing Apple ID → **Trust**.

## Every 7 days (or after a new build)
Repeat "Install a build". **Don't delete the app first.** Installing over it keeps the scan data.

## Stage 0 checks on the iPhone
Do these in order and tick each task in `ROADMAP.md` when it passes.
1. **First install:** follow "Install a build". The app opens on the PhotoScope test screen.
2. **Photos access:** tap **Allow Photos access**. Try "Allow Full Access". "Items in library" shows a number.
3. **A vs B:** tap **Measure 20 newest items**. Write down: Total time A, Total time B, "A and B agree", and any errors. These go into `DECISIONS.md` #9. Don't screenshot your own photos for the repo.
4. **Airplane Mode:** turn on Airplane Mode, measure again. Items only in iCloud must show "Not on device" (not "Failed"). If they show "Failed", write down the error code.
5. **No network:** Settings → Privacy & Security → **App Privacy Report** (turn it on if needed), use the app, then check that PhotoScope shows no network activity.
6. **Re-sign:** after a new build (or a week), re-install with Sideloadly **without deleting the app**. "Saved from last test" must still show the same numbers.

## If something breaks
| Problem | Fix |
|---|---|
| "Untrusted Developer" | Do step 4 again |
| App won't open after a week | Signature expired: re-sign |
| "Maximum number of apps" | Remove another sideloaded app made with the same Apple ID |
| Sideloadly can't see the phone | Reinstall iTunes from apple.com, replug the cable, unlock the phone |
