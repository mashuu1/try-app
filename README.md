# Shot Visualizer for iPhone

Describe a shot by voice or text and see the camera move with stick figures. Native Swift and SwiftUI, with no server and no database.

- **App/** starts the app and holds the icon.
- **Engine/** reads descriptions, calculates the camera, saves projects and makes videos.
- **Views/** has the screens and drawings.
- **Tests/** compares the Swift engine with the browser prototype's results.
- **project.yml** is turned into an Xcode project by [XcodeGen](https://github.com/yonaskolb/XcodeGen).

Requires iOS 17 or later. On iOS 26 or later with Apple Intelligence turned on, the phone's own AI helps with unusual wording. Otherwise the app uses its fixed filming words.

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
