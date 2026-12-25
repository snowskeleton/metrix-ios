# Metrix iOS: working in this repo

An iPhone and iPad app (SwiftUI, iOS 26+) for a [Metrix](https://github.com/snowskeleton/Metrix) analytics server. It uses only the server's public `/api/v1` REST API and has no third-party dependencies. `README.md` describes what it does and how sign-in works.

These rules come from Snowdoku (`github.com/snowskeleton/snowdoku`, `CLAUDE.md`), which the user wants this project to follow in most ways. Where this file says nothing, do what Snowdoku does.

## Layout

| Path | What |
|---|---|
| `App/` | The app, in feature folders (`API/`, `Account/`, `Dashboard/`, `Errors/`, `Manage/`, `Model/`, `Root/` and so on). One type per file. |
| `App/AppIcon.icon/` | The app icon, an Icon Composer file. `assets/icon.png` and `assets/icon-dark.png` (the README's logo) are rendered from it, so export them again with `ictool` when it changes. |
| `AppTests/` | Logic tests (`MetrixTests`). `LiveServerTests` is skipped unless a server is named; see the README. |
| `UITests/` | `MetrixUITests`, against a real server; also skipped by default. |
| `Notes/` | Build notes, one file per change. |
| `project.yml` | The XcodeGen spec `Metrix.xcodeproj` is generated from. Both are committed. |

`App/`, `AppTests/` and `UITests/` are synced folders, so new files show up in Xcode by themselves.

## Ground rules from the user

- **Never hand the user setup steps.** Run tooling yourself. After editing `project.yml`, run `xcodegen generate` and commit the regenerated project. **`project.yml` is the source of truth:** before regenerating, check `git diff Metrix.xcodeproj` for settings the user changed in Xcode (version, signing team, capabilities, build settings) and port them into `project.yml` first, or `xcodegen generate` will wipe them.
- **Never leave `project.pbxproj` changes lying around.** Xcode rewrites the project file often. Whenever `git status` shows it modified, deal with it then: read the diff, then either revert it (`git checkout -- Metrix.xcodeproj/project.pbxproj`) when Xcode only re-serialized it (empty `explicitFileTypes`/`explicitFolders` dropped, `explicitFileType` on the app product), or port a real change into `project.yml`, regenerate and commit. A change can also need other files, like `Info.plist`, so don't revert or commit blindly. `xcodegen generate` followed by an empty `git diff` proves the committed file is the canonical one. Never stash these rewrites.
- **Always commit and push**, to `dev`; never to `main` (see Branches). End commit messages with the `Co-Authored-By` trailer. Stage files by name: other sessions may be working in the same checkout.
- **Every change that lands on `dev` adds a build note file**, `Notes/<YYYY-MM-DD>-<slug>.md`, in the same commit or PR (format in `Notes/README.md`): `New:` and `Please test:` lines for testers, in user terms, and `Internal:` lines for work users can't see. Run the tester lines through the **humanizer** skill (embedded mode). Never edit or delete a note file once it's on `dev`.
- **Test what each change needs, at the cheapest level that catches it:**
  - **A bug** (it did something wrong): reproduce it first with whatever test is quickest to write, check it fails on the old code, then fix it. Then keep only the cheapest test that would catch it coming back, a logic test wherever possible.
  - **A behaviour change** (the user wants it to work differently): no reproduction. Make the change, then update or delete the tests that asserted the old behaviour, in the same change. Add a logic test only if the new rule isn't obvious from the code.
  - **A look or wording change**: no new test. Fix whatever existing test it breaks.
  - A UI test is only for what needs a real screen. If it could be written against a model or the API client, it's a logic test.
- **Overlays, not layout shifts.** Transient UI floats over the content and never pushes it around.
- **Wording:** use the `ui-labels` skill (`.claude/skills/ui-labels`) before adding or changing any text users see. Fewest words, names rather than descriptions.
- **Don't hammer the user's laptop during the day.** They use it while you work, so there use at most 4 cores in total (`xcodebuild -jobs 4`, no parallel testing, under `nice -n 15 taskpolicy -b`). The Mac mini (`nugget`) has no such limit. Keep at most 3 simulators booted on either.
- **This repo is public.** Never commit API keys, key IDs, server addresses or tokens.
- **Ask the user's taste, then commit to it.** Don't re-litigate decisions already made.

## Commands

```bash
xcodebuild -project Metrix.xcodeproj -scheme Metrix -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath .build/xcode build

# Logic tests: run these before anything lands on dev
xcodebuild test -project Metrix.xcodeproj -scheme Metrix -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -derivedDataPath .build/xcode -only-testing:MetrixTests
```

## Branches

- **`dev`** is where work lands, and what TestFlight builds are cut from. Commit to it directly, or merge a feature branch through a PR.
- **`main`** is for App Store releases. Once the app is in the App Store it sits on the latest `v*` tag and only ever fast-forwards, to the commit of the next App Store build. Never commit features to it.
- **Feature branches** (`claude/*` and others) start from `dev` and come back through a PR. Work on them in a git worktree, not the main checkout. Get the logic tests passing on the PR's head, then stop: **the user says when to merge.**
- **`phone`**, when the user wants to try unmerged work on a device, is `dev` plus those feature branches merged on top. It's throwaway: rebuilt from `origin/dev` and force-pushed, never merged anywhere. Tell the user which branches it holds.
- **Hotfixes** for the live version branch off `main` (`hotfix/<what>`), ship, then merge back into `dev`.
- Half-done work that lands on `dev` hides behind a flag, so `dev` is always fit to send to testers.

## Releasing (TestFlight and App Store)

The app is "Metrix: Open Source Analytics" in App Store Connect, bundle ID `net.snowskeleton.metrix`. Use the **app-store-connect** skill for the API and its keys.

- **Versions** (`MARKETING_VERSION` in `project.yml`): it starts at 0.0. **Always ask the user before changing it**, for TestFlight or for an App Store release.
- **Build numbers** (`CURRENT_PROJECT_VERSION` in `project.yml`): this is the number of the *next* build to upload, so an archive the user makes in Xcode is right too. After each upload, raise it by one. Numbers are never reused and never reset, not even for a new version. No need to ask.
- **Tags**: every uploaded build gets an annotated tag `build-<N>` on the commit it was built from, pushed right away. The build that ships to the App Store also gets `v<version>`. Never move or delete these tags.

To make a TestFlight build:

1. Start from a clean, pushed `dev` with the logic tests passing. Check App Store Connect and the tags that `CURRENT_PROJECT_VERSION` hasn't been used; the user sometimes uploads from Xcode.
2. Write the notes: `python3 Scripts/build_notes.py build-<N-1> > <file>`. If a change is missing its note, add the file on `dev` first.
3. Archive, then export, which also uploads (`ExportOptions.plist`). Put the archive and export in `.build/release/`. Both take the API key flags from the app-store-connect skill; the export needs the Admin key, because the App Manager key fails with "Cloud signing permission error".
   ```bash
   xcodebuild archive -project Metrix.xcodeproj -scheme Metrix -destination 'generic/platform=iOS' -archivePath .build/release/Metrix.xcarchive -allowProvisioningUpdates <key flags>
   xcodebuild -exportArchive -archivePath .build/release/Metrix.xcarchive -exportOptionsPlist ExportOptions.plist -exportPath .build/release/export -allowProvisioningUpdates <Admin key flags>
   ```
4. Tag `build-<N>` with the notes as the message (subject `TestFlight build <N> (<version>)`, a blank line, then the notes) and push the tag.
5. Wait for `processingState` to be `VALID`, then set What to Test (the build's `betaBuildLocalizations`) from the notes, without the `Internal:` section. The "Internal" group gets every build automatically.
6. Raise `CURRENT_PROJECT_VERSION`, regenerate and push.

**Ask first** before sending a build to external testers, submitting for review or releasing.

Not set up here, unlike Snowdoku: nightly builds, CI, required checks on PRs, and an external tester group.
