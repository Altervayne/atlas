---
name: release-notes
description: Drafts release notes for a version from the delivery reports in .atlas/roadmap/history/. Use when the owner prepares a release.
argument-hint: "<version> [since YYYY-MM-DD]"
---

# Draft release notes

Request: `$ARGUMENTS`. The rules are `.atlas/standards/roadmap.md` section 4 and `.atlas/standards/versioning.md` sections 1 and 6; the project's facts are in `.atlas/overview/releases.md` (write it with the owner first if it is missing, `versioning.md` section 8). Refuse a version that is not valid SemVer (`versioning.md` section 5), and never draft notes for a verification build (`0.0.0-rc.N`).

## 1. Range (you)

The notes cover every history folder dated after the last release. Take the date from the request if it gives one. Otherwise use the last release tag's date (`git describe --tags --abbrev=0 --match 'v*'`, then `git log -1 --format=%as <tag>`; read-only), so a tag that is not a release is ignored. For a release candidate after `rc.1`, the range starts at the previous candidate's tag; for the release, at the last release, candidates included in the range. If there is no release tag, ask the owner. List the matching folders; do not read the reports yourself.

## 2. Draft (doc-keeper, haiku)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** draft `.atlas/docs/release-notes-<version>.md`, headed with the version as people see it (the stage label, `versioning.md` section 1: `beta v0.1.17`).
- **Read first:** `.atlas/standards/roadmap.md` and the reports in the listed folders. Nothing else.
- **Do:**
  - Group the entries into `New`, `Improved`, and `Fixed`. A breaking change (`versioning.md` section 2) goes first, under `Breaking`, with what the user must do.
  - Write one line per entry, in user terms: what the user can now do, or the symptom that is gone.
  - Take `fix-` entries from their `Symptom` line, in the user's words.
  - Leave out `refactor`, `chore`, and `docs` entries unless they change something a user notices.
- **Watch for:** no emoji. Release notes are the one place the owner may use them, and that is the owner's choice, never added on their behalf.
- **Report:** the file path and the count per group.

## 3. Hand over (you)

Read the draft against the reports, then give it to the owner. With the Marketing pack installed, when a note changes what a screen shows, suggest `/marketing refresh` before the release. Once it is transferred to its final home, delete the draft.
