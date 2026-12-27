# D.Raft for iPhone

Describe a shot by voice or text and get a moving stick-figure storyboard, camera move included. No account, no server and no database: everything stays on the iPhone.

- **App/** starts the app and holds the icon.
- **Views/** has the screens, in SwiftUI.
- **Engine/** draws with Core Graphics, saves projects, listens, makes videos and asks Apple Intelligence.
- **Resources/raft.js** has the drawing rules: which words mean what, and where every line goes. It is made from the clickable design, so both always draw alike.
- **Tests/** compares the iPhone's readings and pictures with the design's. **UITests/** uses every screen once.
- **clickable-design/** has the design as a page for the browser.
- **project.yml** is turned into an Xcode project by [XcodeGen](https://github.com/yonaskolb/XcodeGen).

Requires iOS 17 or later.

## How a drawing is made

1. `Engine/Brain.swift` gives the words to the drawing rules. They run inside the app with Apple's JavaScriptCore, without a web page and without internet.
2. The rules answer with a list of numbers: lines, shapes, colors.
3. `Engine/Sketch.swift` draws those numbers with Core Graphics, up to sixty times a second.

Film terms such as "push in" or "low angle" are always read by the rules. Only words that stay open go to Apple Intelligence on the phone (iOS 26 or later, turned on in Settings). It has to quote the words behind every choice, and a choice without real words is ignored (`Engine/SmartReader.swift`, `clickable-design/design/iphone/smart.js`).

## Change the drawing rules

Change them in the design, then run these in `clickable-design/`. They write `Resources/raft.js`, the icons and the fonts.

```
python design/build.py
python design/iphone/build.py
```

## Build without a Mac

1. Put this folder in a GitHub repository. Its contents, including `.github`, must be at the top level.
2. Open the repository's **Actions** tab and wait for "Build iPhone app" to finish.
3. Open the finished run and download a **DRaft-iPhone-app** file (either Mac type works). It contains `DRaft.ipa`, which is not signed yet.
4. The **test-results** downloads have pictures of every screen and the full logs.

The app must be signed before an iPhone will open it, either by a sideloading tool with a free Apple Account (expires after 7 days) or through TestFlight with the paid Apple Developer Program.

## Build with a Mac

```
brew install xcodegen
xcodegen generate
open DRaft.xcodeproj
```
