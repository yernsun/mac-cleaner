# TidyMeter Mac Cleaner

**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português](README.pt.md)

[**Download the latest Mac app (ZIP)**](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [Release notes](https://github.com/yernsun/mac-cleaner/releases/latest) · [Command line](#command-line-and-json) · [FAQ](#faq)

**TidyMeter is a free, open source Mac cleaner and disk space analyzer for macOS.** It ranks folders and large files by disk usage, checks browser and developer caches, and finds duplicate downloads. Click the magnifying glass beside a result to review it in Finder.

**Open source · No ads · No telemetry · No background service**

TidyMeter is read-only. It never moves files, deletes them, empties the Trash, or uploads results. Scans run locally and need no account. You can [inspect the source](Sources), [review the build](.github/workflows/build.yml), or compile the app yourself.

![TidyMeter Mac Cleaner disk space analyzer for macOS showing Chrome, npm, VS Code, Homebrew and pip caches ranked by size](docs/images/tidymeter-mac-cleaner-en.png)

*The screenshots use fictional data. The sizes shown are examples, not predicted savings.*

## What runs on your Mac?

| Feature | What you can verify |
| --- | --- |
| Open code | The [build script](build.sh) compiles the Swift files in [Sources](Sources) with the macOS SDK. It installs no third-party packages or advertising SDKs. |
| Local file analysis | The [folder scanner](Sources/TreeWalk.swift) reads filesystem metadata. The [Downloads check](Sources/Downloads.swift) reads matching-size candidate files to compare hashes and calls `/usr/bin/hdiutil info -plist` to identify mounted images. |
| No tracking | The app includes no analytics, ads, account system, remote command listener, or self-updater. You can inspect the [app entry point](Sources/main.swift) and [Finder actions](Sources/App.swift). |
| No persistent scan history | Scan results and the toolbar language choice live in memory. The [CLI](Sources/CLI.swift) prints to standard output. Saving a report is optional. |
| No resident components | The app installs no login item, privileged helper, launch agent, or background daemon. Quit it with ⌘Q to end the session. |

## Install TidyMeter

| Requirement | Details |
| --- | --- |
| macOS | 13 Ventura or later |
| Hardware | Apple silicon and Intel Macs in one Universal 2 app |
| Languages | English, Simplified Chinese, Traditional Chinese, Japanese, German, French, Spanish and Portuguese |
| License | [Apache 2.0](LICENSE) |

### Download the Mac app

1. [Download the latest stable ZIP for Mac](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip). No GitHub account or sign-in is required.
2. To verify the ZIP, save [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) from the same release alongside it and run `shasum -a 256 -c SHA256SUMS` in that folder.
3. Unzip the archive and move `TidyMeter Mac Cleaner.app` to Applications.

`v1.2.0` and default local builds are ad hoc signed and have not been notarized by Apple. macOS may block these builds. For later versions, check the [release notes](https://github.com/yernsun/mac-cleaner/releases) for Developer ID signing and notarization status.

### Build from source

On a Mac with Xcode and its Swift compiler installed, run

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

The [GitHub Actions workflow](.github/workflows/build.yml) builds both architectures on pushes, pull requests to `main`, and manual runs. It extracts the ZIP, checks the app signature and runs the tests before uploading the archive.

## How to free up disk space on a Mac

Start with **Quick Scan** (⌘R). It checks known cache and app data locations and the top level of Downloads. Choose **Scan Home** for a broader view or **Choose Folder** (⌘O) to inspect one project.

| What you want to find | Where to look | What to check |
| --- | --- | --- |
| Browser and developer caches | **Caches** | Review Chrome, npm, pip, uv, Homebrew and Xcode caches. Prefer the app’s own cleanup tools and keep packages needed offline. |
| Old installer files | **Unmounted DMGs** | Check that installation is complete and that the disk image contains no unique files. |
| Duplicate downloads | **Duplicates** | Follow the suggested original link before selecting extra copies in Finder. |
| Large files and folders | **Folders** and **Large Files** | Drill into a folder or see files using at least 100 MB across the scanned tree. |
| Docker disks, local AI models and backups | **Review carefully** | Check dependencies and recovery options. These items are excluded from the priority total. |

For example, if a project grows after a build, choose the project folder, open its largest subfolder, then select the magnifying glass to reveal an item in Finder. After you archive or remove files yourself, click **Rescan** to measure the change.

## How does the duplicate file finder work?

Quick Scan groups same-size local files of at least 1 MB in the top level of Downloads, then compares their SHA-256 hashes. It suggests one copy to keep and lists the others. **Select in Finder** selects only the displayed extra copies. Review their names and uses before deciding what to remove.

![TidyMeter duplicate file finder in dark mode showing sample extra downloads, suggested originals and file sizes](docs/images/tidymeter-duplicate-finder-en.png)

Duplicate detection skips disk images with a `.dmg` extension, hard-linked files and cloud placeholders. A folder scan reports sizes only. It does not perform a disk-wide duplicate search.

## Command line and JSON

The CLI is part of the app. These examples use a local build from the repository root.

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# Review caches, unmounted disk images and duplicate downloads.
"$tidymeter" --quick --lang en

# List the largest folders and files in Documents.
"$tidymeter" --scan "$HOME/Documents"

# Save a machine-readable folder report.
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

Both commands accept `--json` and `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt`. The GUI follows the system language by default and lets you switch languages for the current session in the globe menu without rescanning. The CLI uses the system language unless you pass `--lang`. Regional tags such as `de-AT`, `fr-CA` and `es-MX` select the corresponding language. Both `pt-BR` and `pt-PT` use the same Brazilian Portuguese translation.

- Text output for a folder scan lists up to 25 folders and 25 files. JSON includes every entry that meets the 100 MB display threshold, with sizes in bytes.
- The Quick Scan JSON keys under `items` are `cache`, `image`, `duplicate`, and `review` in every language.
- JSON reports can include full paths and filenames. Review them before sharing.

## FAQ

### Is this Mac cleaner free?

Yes. TidyMeter is a free Mac cleaner for reviewing disk usage and planning manual cleanup. The source code is available under the Apache 2.0 license. The app has no paid tier or in-app purchases.

### How can I check for a backdoor or hidden network activity?

Review the [runtime code](Sources) and [workflow](.github/workflows/build.yml) at the commit you plan to use. The app has no built-in network client or remote code download mechanism. Checking the ZIP against `SHA256SUMS` from the [same release](https://github.com/yernsun/mac-cleaner/releases/latest) verifies that the download matches the published archive. You can also build directly from the reviewed source.

### How do I uninstall TidyMeter?

Quit TidyMeter and move `TidyMeter Mac Cleaner.app` to the Trash. There is no helper service to uninstall or scan database to remove. Delete any ZIP or reports you saved separately if you no longer need them. macOS may retain standard window, permission, or diagnostic records.

### Does TidyMeter automatically delete junk files?

No. TidyMeter shows what is using space and opens the relevant items in Finder. Clearing a browser cache, removing an installer or emptying the Trash is always your decision.

### Why does a folder total exceed the visible file sizes?

The total includes items smaller than 100 MB. Each parent folder also includes its children, so adding totals across levels counts the same space more than once. A folder scan measures allocated disk blocks, stays on one volume, skips symbolic link targets and counts hard-linked files once per traversal.

### Why did free space change by less than the size of the files I removed?

Files in the Trash, APFS shared blocks and local snapshots can still occupy space. The macOS estimate for available space already includes free space. See Apple’s guides to [disk capacity](https://support.apple.com/guide/disk-utility/dskutl1005/mac) and [Time Machine local snapshots](https://support.apple.com/en-us/102154).

### Why are some folders only partially readable?

macOS permissions, offline folders and items that change during a scan can limit the results. Open **Scan Details** for skipped paths. Terminal and the GUI may have different access permissions. **Check Trash** covers the current user’s home Trash only.

## Development

TidyMeter is written in Swift and SwiftUI. Translations and localized permission prompts live in [Resources](Resources). The tests check matching translation keys, format placeholders, localized CLI output and filesystem accounting. To regenerate the screenshots on macOS, run `./Tools/screenshots.sh`. The renderer uses [sample data](Tools/Preview.swift) and the app’s own SwiftUI views.

### Publishing a release

First [configure Apple signing and notarization](docs/NOTARIZATION.md). Update `CFBundleShortVersionString` in [Info.plist](Resources/Info.plist), increment `CFBundleVersion`, then commit and push the change. Tag that commit with the matching `vX.Y.Z` version. Use the tag message for the release notes.

```bash
tag="v$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
git tag -a "$tag"
git push origin "refs/tags/$tag"
```

GitHub Actions verifies the version, runs tests, signs the app with Developer ID and submits it to Apple. After acceptance, it staples the ticket, checks the final ZIP with Gatekeeper and publishes it with `SHA256SUMS`. Missing credentials or a failed check stop publication. Branch builds and pull requests never publish a release.
