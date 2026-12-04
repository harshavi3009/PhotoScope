# CLAUDE.md: read this first

You are helping build **PhotoScope**, a private, offline iPhone photo-library size analyser (SwiftUI + PhotoKit).

## Who you're working with
- Student builders who are beginners at iOS/Swift and dev tooling.
- Explain what you're doing at each step in plain words. Explain git and terminal commands before you run them.
- Ask before writing big chunks of code (more than about 100 lines) or before changing anything in `docs/DECISIONS.md`.
- **No one on the team has a Mac.** You can't run Xcode locally. Builds and tests run on GitHub Actions (macOS runner). Check results in CI logs.
- CI builds an **unsigned** `.ipa`. We install it with Sideloadly and a free Apple ID (see `docs/INSTALL.md`). Never add signing secrets to CI, and never change the bundle ID.

## Before you write any code
1. Read `docs/PRIVACY.md`. If a change would break a rule there, **stop and say so**.
2. Ask which role the person is working as (`docs/ROLES.md`) and find their next task in `docs/ROADMAP.md`.
3. Check `docs/DECISIONS.md` so you don't re-open something already settled.

## Hard rules (short version)
- No networking code, no third-party packages, no analytics/ads/crash SDKs.
- Every PhotoKit request sets `isNetworkAccessAllowed = false`.
- No deletion unless the task is in Stage 4 of the roadmap.
- Never log asset IDs, filenames or metadata in plain text.
- The repo is **public**: no secrets, real photos or personal info in code, issues or PRs.

## How to work
- One task = one branch = one small pull request (PR).
- Swift style: `async/await`, `@Observable`, iOS 17+, Apple frameworks only.
- Add or update a unit test for any logic change.
- When done: tick the task in `ROADMAP.md`, note any new decision in `DECISIONS.md`, and keep docs short.
