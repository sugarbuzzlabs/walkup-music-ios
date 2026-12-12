# Base Hitz / WalkoutDJ

An offline iOS app for coaches and parents to run baseball walk-up music from the dugout. Manage teams and rosters, arrange batting lineups, assign player song clips, and control warm-up playlists, inning-break music, and sound effects from one device.

The project target is **WalkoutDJ**. The checked-in build currently displays **HypeDeck**; the product is presented as **Base Hitz**. These names are documented without changing app identity or signing configuration.

## Architecture

- **Swift 6 + SwiftUI:** screens and reusable components observe shared services on the main actor.
- **AVFoundation:** `AudioManager` owns main playback, clip offsets, fades, automatic stops, and a separate sound-effects player with volume ducking.
- **PlaybackQueue:** a value type handles next/previous, repeat, shuffled order, and safe clip offsets. The app and platform-independent tests share this code.
- **Local storage:** Codable models are persisted as JSON. Imported audio/photos are copied into the app's Documents directory. `StorageManager` coordinates team-scoped data and backward-compatible decoding.
- **XcodeGen:** `project.yml` is the source of truth; the generated Xcode project stays untracked.

This repository plays imported local audio files. It does not include cloud sync or a streaming service integration.

## Build and test

Requirements: Xcode with an iOS 18+ SDK and XcodeGen. Use your own signing team for device builds.

```sh
xcodegen generate
xcodebuild -scheme WalkoutDJ -destination 'generic/platform=iOS Simulator' -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build
```

Run the focused queue tests without an iOS simulator:

```sh
swift test --scratch-path build/SwiftTests
```

The same XCTest cases are wired into the generated `WalkoutDJTests` target. In Xcode, select an installed simulator and use Product → Test, or run `xcodebuild test` with that simulator as the destination. Tests cover empty queues, end-of-queue behavior, repeat, previous/restart thresholds, shuffle continuity, and missing or invalid clip offsets. They exercise production queue code; audible playback, interruptions, timing/fades, and Bluetooth routing still require device testing.

## App Store status

Base Hitz is described as a shipped iOS product by the project owner and the Sugarbuzz Labs product site. A canonical App Store listing URL and released version are not recorded in this repository yet. Add the verified listing here before using this section as a download link; the source checkout alone does not establish the currently published binary or its feature set.

## Screenshots

Place current release screenshots in `docs/screenshots/` and replace these placeholders:

- Roster and player song setup
- Batting lineup
- Game Day playback
- Stadium soundboard and playlists

Historical planning documents are retained in `docs/archive/planning/`. They describe earlier work and are not the current product specification.
