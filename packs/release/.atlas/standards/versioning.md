# Versioning Standards

How the product's version number is written, moved, read, and tagged. Read by the planner, the implementer, the qa, and the doc-keeper as soon as a task touches the product version, the build or update chain, a release, a tag, or release notes. Read with `.atlas/standards/roadmap.md` section 4 (release notes). The project's own facts (where the version is written, the current stage, the branch flow) live in `.atlas/overview/releases.md` (section 8).

---

## 1. The scheme

- **The product version is Semantic Versioning 2.0.0:** `MAJOR.MINOR.PATCH`, or `MAJOR.MINOR.PATCH-rc.N`. Always three numbers, no leading zeros, no `v` inside the string, no build metadata (`+...`).
- **The only pre-release identifier is `rc.N`, N from 1.** A version string never contains "alpha" or "beta": those are stages, and the stage comes from the number.
- **The stage is derived from the number, never written into it:**

| Number | Stage | Shown to people as |
| --- | --- | --- |
| `0.0.PATCH` | alpha | `alpha v0.0.1` |
| `0.MINOR.PATCH`, MINOR >= 1 | beta | `beta v0.1.17` |
| `X.Y.Z-rc.N`, X >= 1 | release candidate | `v1.0.0-rc.1` |
| `X.Y.Z`, X >= 1 | release | `v1.0.0` |
| `0.0.0-rc.N` | verification build (section 7) | `test build 0.0.0-rc.1` |

- **The stage label is computed from the number in one place in the code** and used wherever a person reads the version: the interface, logs, release notes, the tag message. It is never stored, never signed, never part of a file name. Reason: a label written by hand drifts from the number it describes.

## 2. What moves a number

**Breaking** means a change the previous version's users or data cannot absorb: the public contract (API routes and fields, command-line flags, configuration keys, a plugin interface, error codes), the install and update chain (an installation can no longer update straight from the previous version), or a data format on disk that the previous version cannot read.

| Stage | MAJOR | MINOR | PATCH |
| --- | --- | --- | --- |
| Alpha | never | never | every release, whatever it holds, breaking included |
| Beta | never | a breaking change, or a new feature | fixes only |
| From 1.0.0 | a breaking change | a backward-compatible feature | fixes only |

- **The stage changes on the owner's criteria,** written in `releases.md`: what makes the product beta (the release that carries it is `0.1.0`), and what makes it ready for `1.0.0` (reached through `1.0.0-rc.N`). They are judged by the owner when the time comes, not by a count.
- **Beta may break, but a breaking change moves MINOR** and is stated in the release notes. From 1.0.0 a breaking change moves MAJOR and nothing else may.
- **A release holds one number change: the highest that applies.** Lower numbers reset to 0 (`0.1.17`, then `0.2.0`).

## 3. Release candidates

- **Every `X.Y.0` from `1.0.0` on goes through release candidates** (`1.0.0` itself, minors, and majors; not patches). A patch release goes out directly. No `-rc.N` below `1.0.0`, except verification builds (section 7).
- **Feature freeze from `rc.1`:** between `rc.N` and the release, only fixes land. A fix that needs code makes `rc.N+1`.
- **The release is the last candidate's code plus the version change** (the `-rc.N` suffix removed), nothing else. Reason: what was tested is what ships.
- **Precedence is SemVer's:** `1.0.0-rc.1 < 1.0.0-rc.2 < 1.0.0 < 1.0.1 < 1.1.0-rc.1 < 1.1.0`. Numeric parts compare as numbers (`rc.10 > rc.2`).

## 4. A contract version is separate

Only for a product that exposes a versioned interface: an API path (`/api/v1`), a protocol, a plugin API, a file format with its own version field.

- **The contract version is not the product version.** The product version says which build runs; the contract version says which contract it speaks. The two are never merged into one string.
- **Before 1.0.0 the contract may change in any release.** From 1.0.0 it is frozen: additive changes only (a new route, a new optional field).
- **A new contract version comes only with a product MAJOR.** Whether the old one stays served beside it is decided in that release.
- Anything that reports a version (an API description document, a version endpoint, an about screen) carries the full product version string, beside the contract version where both apply.

## 5. One source of truth

- **The product version is written in one place**, named in `releases.md` (`package.json`, `Cargo.toml`, `Directory.Build.props`, `tauri.conf.json`, or the like). The build, the packaging scripts, and the file names read it from there. When a second file must carry it (an app manifest), a script copies it at build time; nobody types it twice.
- **Platform version fields derive from it, never by hand,** and never decide anything: Windows file and assembly versions (`X.Y.Z.0`, four numbers, no suffix), Android `versionCode`, store build numbers. The pre-release suffix lives only in the full string. Reason: those fields cannot hold `-rc.N`, so comparing them takes `1.0.0-rc.2` for `1.0.0`.
- **Comparisons use SemVer precedence on the full string,** never a platform version type that cannot hold a pre-release (`System.Version`, PowerShell's `[version]`, a float). "This build matches this package" means the two full strings are equal.
- **Strictly newer:** an update is offered and installed only when its version has higher precedence than the installed one. A candidate is offered only when it is newer than what runs: an installation on `1.0.0` never sees `1.0.0-rc.2`.
- **File names carry the full string** (`app-1.0.0-rc.1.zip`). A name is a hint; when the package is signed, the signed content decides.
- **A malformed version is refused at every entry:** the version file, a package, a file name, a script option, an installer. `1.2`, `v1.2.0`, `1.2.0.0`, `1.0.0-beta.1`, `1.0.0-rc.0`, and `1.0.0-rc.01` are all invalid.

## 6. Who changes it, when, and the tag

- **The version changes only in the release commit, never on a plain merge.** Between releases the version file keeps the last released value. The first value (`0.0.1`) is set once.
- **The release follows the branch flow in `releases.md`.** Git is the owner's: agents prepare the version change and the notes, the owner commits, merges, and tags. The `release` skill runs these steps in order and hands the owner the commands.
- **The tag is `v` + version, annotated, on the commit the release is built from:** `v0.0.1`, `v1.0.0-rc.1`, `v1.0.0`. Its message is the stage label and a one-line summary (`alpha v0.0.1 - first build that installs`). A tag is never moved or reused: a bad release is replaced by the next number.
- **Release notes** are drafted by the `release-notes` skill (`roadmap.md` section 4) and headed with the stage label. The range starts at the last release tag, found with `git describe --tags --abbrev=0 --match 'v*'`, so a tag that is not a release is ignored. A candidate's notes list only what it changes since the previous candidate; the release's notes cover everything since the last release.

## 7. Verification builds

- **A build made only to test the install and update chain is `0.0.0-rc.N`.** `0.0.0` is not a release number, so these sort below every real release (`0.0.0-rc.N < 0.0.1`): a stray build can never be offered to a real installation as an update.
- They are built like any release (set the version, build, put the version back), never tagged, never published, never in release notes. They show as `test build`.
- A test machine that ran one goes back to a snapshot before its first real install; nothing updates from a verification build to a real release.

## 8. The project's facts: `.atlas/overview/releases.md`

What this standard leaves to each project, one short section each. When the file is missing, the Manager writes it with the owner the first time a task touches the version, reading the build files for what they already show.

- **Where the version is written,** and every file or field derived from it, with the script that copies it.
- **Where the stage label is computed,** once it exists.
- **The current stage and version,** and the owner's criteria for beta and for `1.0.0`.
- **The branch flow of a release** (for example: a `release/<version>` branch from `develop`, merged into `develop`, then into `main`, built from `main`), and how a release is built: the command, and whether it signs (then the owner runs it).
- **The gates a release passes** before its version changes: the build and test commands, when they differ from `tech-stack.md`.
- **Where a release is published,** and how: the channel (a GitHub release, a store, a package registry), the command, and the artifacts it carries.
- **The contract version,** if the product has one (section 4), and where it appears.
- **Verification builds:** used or not, and where their test scenarios live.
- **Known gaps:** code that does not follow this standard yet, each with its file and the task that will fix it.

## 9. Checklist

- [ ] The version is valid SemVer: three numbers, `-rc.N` as the only suffix, no stage word.
- [ ] It changed only in a release commit, in its one home; derived fields were not edited by hand.
- [ ] No code compares a platform version field or parses the product version with a type that cannot hold `-rc.N`.
- [ ] A change between candidates is a fix; the release equals the last candidate plus the version change.
- [ ] The contract version did not move without a product MAJOR.
- [ ] A verification build is `0.0.0-rc.N`, never tagged or published.
- [ ] The tag is `v<version>`, annotated, on the commit the release is built from.
