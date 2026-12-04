# Product: refined idea

## Problem
The iPhone Photos app has no library-wide "largest first" view. You can't easily see which items eat your storage.

## Goal
A trustworthy, fully offline view of what's big in your library. **The user decides. The app never decides for them.**

## Principles
1. **Private by design.** On-device only. See `PRIVACY.md`.
2. **Honest numbers.** Every size has a status: Measured, Not on device (in iCloud), Failed, or Pending.
3. **Useful before clever.** A reliable largest-first list beats AI features.
4. **User in control.** Scans start when the user taps. No auto-select, no auto-delete.

## v1 scope (read-only)
- Ask for Photos access. Works with **full or limited** access.
- Scan button with progress, pause and cancel.
- **Largest-first list**: thumbnail, size (MB/GB), type, date.
- Basic filters: Photos / Videos / Live Photos / Screenshots / Screen recordings.
- Item detail: size breakdown by resource, dimensions, duration, date.
- Overview: total measured, count not measured, breakdown by type.
- Settings: "What PhotoScope stores" screen + **Clear all data** button.

## Out of v1 (later stages)
Duplicates, similar photos, burst review, deletion, an online/iCloud scan (maybe never).

## What "size" means (proposed)
- **Media size** = the sum of the bytes of all resources of an asset **that are already on the phone** (original + edited + Live Photo video + RAW).
- The detail view shows the breakdown per resource.
- The label is always "Media size", never "space you'll free". iOS may free a different amount.
- Items stored only in iCloud show **"Not on device"**. The app does not download them.

## Target user
Personal tool first (us). Publishing comes later, if ever.
