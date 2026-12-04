# Roles (not assigned yet)

Fill in the Owner once you decide. One person can hold more than one role.

## 1. Build & Install [BUILD]
**Owner:** _unassigned_
Owns `project.yml`, GitHub Actions, the unsigned `.ipa`, and installing it with Sideloadly (`INSTALL.md`). Should be whoever has the test iPhone, because it needs a **re-sign every 7 days**.
**Starter prompt for Claude:**
> Read CLAUDE.md and docs/. I'm the Build & Install role. Help me with the next [BUILD] task in ROADMAP.md, step by step.

## 2. Photos & Scan Engine [ENGINE]
**Owner:** _unassigned_
Owns PhotoKit access, size measurement, `ScanCoordinator`, `ScanCache`, and the unit tests for them.
**Starter prompt:**
> Read CLAUDE.md and docs/. I'm the Photos & Scan Engine role. Help me with the next [ENGINE] task in ROADMAP.md.

## 3. App UI [UI]
**Owner:** _unassigned_
Owns the SwiftUI screens: permission, list, detail, filters, overview, settings. Also accessibility and dark mode.
**Starter prompt:**
> Read CLAUDE.md and docs/. I'm the App UI role. Help me with the next [UI] task in ROADMAP.md. Use sample data until the engine is ready.

## 4. Privacy & QA [PRIV]
**Owner:** _unassigned_
Owns `PRIVACY.md`, the privacy-check script, the privacy manifest, the test plans, Airplane Mode and App Privacy Report checks, and reviewing every PR against the privacy rules.
**Starter prompt:**
> Read CLAUDE.md and docs/. I'm the Privacy & QA role. Help me with the next [PRIV] task in ROADMAP.md.

## Shared rules
- Every PR gets reviewed by the other person.
- Privacy & QA can block any PR that breaks `PRIVACY.md`.
