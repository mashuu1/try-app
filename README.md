# Shot Visualizer for iPhone

Describe a shot by voice or text and see the camera move with stick figures. Native Swift and SwiftUI, with no server and no database.

- **App/** starts the app and holds the icon.
- **Engine/** reads descriptions, calculates the camera, saves projects and makes videos.
- **Views/** has the screens and drawings.
- **Tests/** compares the Swift engine with the browser prototype's results.
- **clickable-design/** has the new look, D.Raft, as a page for the browser. The app doesn't use it yet.
- **project.yml** is turned into an Xcode project by [XcodeGen](https://github.com/yonaskolb/XcodeGen).

Requires iOS 17 or later.

## How a description is read

- **Film terms** such as "push in" or "low angle" are certain. The app reads them itself and nothing overrules them (`Engine/FilmTerms.swift`).
- **Everyday words** are read by Apple Intelligence on the phone (iOS 26 or later, turned on in Settings). It has to quote the words behind every choice, and a choice without real words is ignored. It also counts the people and splits a scene into shots (`Engine/SmartReader.swift`, `Engine/ShotMaker.swift`).
- **Without Apple Intelligence** the app uses its fixed word list for everything (`Engine/ShotReader.swift`).

## Build without a Mac

1. Put this folder in a GitHub repository. Its contents, including `.github`, must be at the top level.
2. Open the repository's **Actions** tab and wait for "Build iPhone app" to finish.
3. Open the finished run and download a **ShotVisualizer-iPhone-app** file (either Mac type works). It contains `ShotVisualizer.ipa`, which is not signed yet.
4. The **test-results** downloads have screenshots and the full logs.

The app must be signed before an iPhone will open it, either by a sideloading tool with a free Apple Account (expires after 7 days) or through TestFlight with the paid Apple Developer Program.

## Build with a Mac

```
brew install xcodegen
xcodegen generate
open ShotVisualizer.xcodeproj
```
