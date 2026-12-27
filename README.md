# D.Raft for iPhone

Describe a shot by voice or text and get a moving stick-figure storyboard, camera move included. No account, no server and no database: everything stays on the iPhone.

## Try it on a Mac

1. Get **Xcode** from the Mac App Store and open it once. When it asks what to download, choose **iOS**. That brings the simulated iPhone.
2. On this page, click **Code**, then **Download ZIP**. Unzip it.
3. Double-click **DRaft.xcodeproj**. If the Mac asks whether you trust it, agree.
4. At the top of the window, next to "DRaft", choose an iPhone, such as "iPhone 18 Pro".
5. Press the **▶** button. The first time takes a few minutes. Then D.Raft opens in a simulated iPhone.

You don't need an iPhone or an Apple Account for this. The newest Xcode needs a Mac with an Apple chip and macOS 26.6 or later.

### On your own iPhone

1. Connect the iPhone with a cable, unlock it and trust the Mac.
2. In Xcode, open **Xcode > Settings > Apple Accounts** and add your Apple Account. A free one is enough.
3. Click the blue **DRaft** line at the top of the file list, then **Signing & Capabilities**. If there is a button **Set Up Signing**, click it. Choose your name as the **Team**.
4. Choose your iPhone at the top of the window and press **▶**.
5. The first time, the iPhone wants two things: **Developer Mode** (Settings > Privacy & Security) and trust in your account (Settings > General > VPN & Device Management). Then press **▶** again.

With a free account, the app opens for 7 days. After that, press **▶** again.

### Without Xcode

Open **clickable-design/iphone-design.html** in a browser. It is the design as a page, and it works on any computer.

## What is in here

- **App/** starts the app and holds the icon.
- **Views/** has the screens, in SwiftUI.
- **Engine/** draws with Core Graphics, saves projects, listens, makes videos and asks Apple Intelligence.
- **Resources/raft.js** has the drawing rules: which words mean what, and where every line goes. It is made from the clickable design, so both always draw alike.
- **Tests/** compares the iPhone's readings and pictures with the design's. **UITests/** uses every screen once.
- **clickable-design/** has the design as a page for the browser.
- **AGENTS.md** has the decisions behind the app, for an AI assistant that goes on with the work. Claude finds it through **CLAUDE.md**.
- **DRaft.xcodeproj** is the project for Xcode, and **Info.plist** has the app's name, fonts and permissions. New Swift files in App, Engine and Views belong to the project by themselves. Other new files have to be added to it.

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
3. Open the finished run and download **DRaft-iPhone-app**. It contains `DRaft.ipa`, which is not signed yet.
4. The **test-results** downloads have pictures of every screen and the full logs.

The app must be signed before an iPhone will open it, either by a sideloading tool with a free Apple Account (expires after 7 days) or through TestFlight with the paid Apple Developer Program.
