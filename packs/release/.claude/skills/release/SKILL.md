---
name: release
description: Prepares a release of the product - picks the version with the owner, checks the project is ready, runs the gates, changes the version in its one home, drafts the notes, builds, and hands the owner the commit, merge, tag, and publish commands. Use when the owner asks for a release, a release candidate, or a verification build.
argument-hint: "[patch | minor | major | rc | final | test | <version>]"
disable-model-invocation: true
---

# Prepare a release

Request: `$ARGUMENTS`. The rules are `.atlas/standards/versioning.md`; the project's facts are in `.atlas/overview/releases.md`. This skill runs the steps and never restates the rules: each step names the section it applies. Git is the owner's (`.atlas/standards/essentials.md` section 4): you prepare the release, the owner commits, merges, tags, and publishes.

Stop at the first step that fails, say why in one line, and say what would unblock it. Nothing is changed before step 5.

## 1. The facts (you)

- Read `.atlas/overview/releases.md`. When it is missing, write it with the owner first (`versioning.md` section 8), reading the build files for what they already show, then come back here.
- Read the current version from its one home (`versioning.md` section 5) and the last release tag: `git describe --tags --abbrev=0 --match 'v*'` (read-only). Note the stage the current version is in (`versioning.md` section 1).
- List the history folders dated after that tag (`.atlas/roadmap/history/`). Do not read the reports yet.

## 2. The version (you, with the owner)

Work out the next version from the request, the stage, and the deliveries since the last release:

- **`patch`, `minor`, `major`:** apply the table of `versioning.md` section 2 for the current stage, the highest change that applies, lower numbers reset. A request that the table forbids (a `major` before `1.0.0`, a `patch` that holds a feature in beta) is refused with the rule.
- **No kind given:** propose one. The folder names say feature or fix; for breaking changes, grep the listed reports for a `Breaking` line rather than reading them whole. Breaking by `versioning.md` section 2, then features, then fixes.
- **Release candidates** (`versioning.md` section 3): every `X.Y.0` from `1.0.0` on goes through them, so a `minor` or `major` from `1.0.0` becomes `X.Y.0-rc.1`. `rc` makes the next candidate of the current one; it must hold fixes only since the previous candidate. `final` drops the suffix from the last candidate: refuse it when anything but the version changed since that candidate's tag (`git diff --stat <rc-tag>..HEAD`, read-only), and offer a new candidate instead.
- **A stage change** (`0.0.x` to `0.1.0`, or the road to `1.0.0`) happens only on the owner's criteria in `releases.md` (`versioning.md` section 2): ask, never assume.
- **`test`:** a verification build, `0.0.0-rc.N` with the next N (`versioning.md` section 7). It is never tagged, published, or given notes.
- **An explicit `<version>`:** checked against all of the above.

Validate the result (`versioning.md` section 5: three numbers, `-rc.N` the only suffix, strictly newer than the last release), and check that its tag does not exist yet (`git tag -l v<version>`). Then ask the owner one question: the version as people see it (the stage label, `versioning.md` section 1), the kind of change, and the deliveries it holds, with your proposal as the recommended answer.

## 3. Ready (you, read-only)

- **The branch flow** in `releases.md` (`versioning.md` section 6). When the release needs a branch that does not exist, or the current branch is not the one the flow builds from, ask the owner to create or switch it, and wait.
- **The tree is clean** (`git status --short`): uncommitted work would ship untested or be left out. Ask the owner to commit or set it aside.
- **Known gaps** in `releases.md` that touch the version or the update chain: name them to the owner, who decides whether they block.

## 4. Gates (qa, sonnet)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** verify the code at this commit is releasable as `<version>`.
- **Read first:** `.atlas/overview/releases.md`, `.atlas/overview/tech-stack.md`, and `versioning.md` section 9.
- **Do:** run the build and the tests the project names (`releases.md`, else `tech-stack.md`), and check the code against the `versioning.md` checklist items that apply before the version changes: no comparison of platform version fields, no parse of the product version with a type that cannot hold `-rc.N`.
- **Report:** a verdict, each gate with its result, and any finding with its file and line.

A failing gate stops the release: the fix is a task of its own, and the release starts again from step 1 after it lands.

## 5. The version change (implementer, sonnet; or you, for one file)

- Set the version in its one home only (`versioning.md` section 5). When `releases.md` names a script that copies it into derived files, run it; never type the version into a second file.
- Report every file that changed. Nothing else may change.
- For a verification build, note the version to restore after the build (step 7).

## 6. The notes

For a release or a candidate, run the `release-notes` skill with the version: it drafts `.atlas/docs/release-notes-<version>.md` from the same range (`versioning.md` section 6). A verification build gets none.

## 7. The build

- Build as `releases.md` says. When the build signs, uses a key or a password, or publishes, it is the owner's: give them the exact command and wait for their result, never run it and never read the key or the password.
- Otherwise dispatch qa (sonnet) to run it and report each artifact with its path and size. Check every file name carries the full version string (`versioning.md` section 5).
- For a verification build, put the version back to the one noted in step 5 once it is built (`versioning.md` section 7). The build is then for the owner's test machine only.

## 8. Hand over (you)

Give the owner, in order, each command in its own block, in the form their preferences ask for:

1. **The release commit:** the version files from step 5 by name (and the notes, if they are kept in the repository), message saying the version as people see it.
2. **The merges** the branch flow in `releases.md` calls for, in order.
3. **The tag** (`versioning.md` section 6): annotated, on the commit the release is built from, `git tag -a v<version> -m "<stage label> v<version> - <one-line summary>"`, then the push of that tag.
4. **The publish step** `releases.md` names, with the notes and the artifacts from step 7: for a GitHub release, `gh release create v<version> <artifacts> --title "<stage label> v<version>" --notes-file .atlas/docs/release-notes-<version>.md`, with `--prerelease` for a candidate.

A verification build gets none of these: report the artifacts and where the version was put back.

Once the owner says the release is out:

- Update `releases.md`: the current stage and version, and a known gap closed or opened by this release.
- Delete the notes draft once it has reached its final home (`release-notes` step 3).
- With the Marketing pack installed, when the notes change what a screen shows, suggest `/marketing refresh`.
