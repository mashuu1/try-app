# D.Raft: notes for the AI assistant

Read this first. It holds what was decided while the app was made, so the work can go on from any computer. When the owner decides something new, write it here in the same change.

## The app

An editor describes a shot in words. D.Raft draws it as a moving stick-figure storyboard, camera move included, and tells the videographer how to film it. The promise is that the drawing follows the words. Stick figures are fine. A wrong camera move is not.

- Native Swift on the iPhone, iOS 17 or later. No server, no database, no account. Follow Apple's Human Interface Guidelines.
- Main phone to design for: iPhone 16 Pro Max.
- It costs nothing to build: GitHub's Macs compile and test every upload.

## How to work with the owner

- Use plain words, short answers and few steps. No code talk.
- Show changes to the look in the clickable design first. Upload to GitHub only when the owner says so, several changes at once.
- Say beforehand how long things take. An upload takes seconds, but one round of tests on GitHub takes 20 to 30 minutes.
- Say honestly what was tested and what wasn't.
- This repository is public. Never put names, email addresses, passwords or the owner's own storyboards in it.
- More than one computer is used. Get the newest version from GitHub before you start. Before you stop, ask whether to upload, or the copies drift apart.

## Where things are

| Place | What it is |
|---|---|
| `clickable-design/iphone-design.html` | The design as a page for the browser. It is built from the files below, so don't edit it. |
| `clickable-design/design/screens.html` | Every screen of the design |
| `clickable-design/shot-visualizer.html` | The drawing rules: words, people, things, places, camera |
| `clickable-design/design/adviser.js` | The shot suggestions |
| `clickable-design/design/iphone/` | Turns the rules into the iPhone's copy. `smart.js` limits what Apple Intelligence may decide |
| `clickable-design/design/tests/` | 2,391 test sentences and the test tools. Read its README.md |
| `App/`, `Engine/`, `Views/` | The iPhone app in Swift |
| `Resources/raft.js` | The drawing rules inside the app. Made from the design: never edit it by hand |
| `DRaft.xcodeproj` | The project for Xcode. README.md has the steps to run it on a Mac |

The screens, the drawing on the screen, voice, saving, video and sharing are Swift. The drawing rules are shared: the same rules run in the design and, through Apple's JavaScriptCore, in the app. That works without internet and keeps both alike. Say this openly, because the owner asked for a native app.

## How to change something

**The look:** change `design/screens.html`, build, and look at it in a browser. When the owner likes it, make the same change in `Views/`.

**The drawing rules:** change `shot-visualizer.html`, then run these in `clickable-design/`. They need Python and nothing else.

    python -X utf8 design/build.py
    python -X utf8 design/iphone/build.py

**Then test**, also in `clickable-design/`. These need Edge or Chrome.

    S="$PWD/design/tests"
    bash "$S/act/round.sh" "$S" - "" 6 290               # counts the sentences that are fully drawn
    python -X utf8 design/tests/iphone/same.py "$S" 0 2  # the app's copy against the design, then again with 1 2
    python -X utf8 design/tests/iphone/smart.py "$S"
    python -X utf8 design/tests/iphone/expected.py "$S"  # writes Tests/expected.json, which GitHub's Macs compare with

- The design page forgets its storyboards when it is reloaded or closed. If the owner has it open, test on a copy with another file name.
- New Swift files in `App/`, `Engine/` and `Views/` belong to the Xcode project by themselves. New files in `Resources/`, `Tests/` or `UITests/` must be added to `DRaft.xcodeproj/project.pbxproj`.
- "Run" in Xcode uses the finished (Release) build, because it moves more smoothly.
- The app's ID is `app.draft.prototype`. With an Apple Account, the account's team number is added to it, so two people never have the same one.

## The tests on GitHub

`.github/workflows/build.yml` tests every upload with Xcode 26 and Xcode 27. It compares readings and drawings with the design, uses every page once like a person would, and makes the file for real iPhones.

- Results without signing in: `https://api.github.com/repos/mashuu1/try-app/actions/runs`, then `/actions/runs/<id>/jobs`, then `/check-runs/<job id>/annotations`. Errors are listed there as "Build problems".
- Pictures and logs are downloads and need a GitHub sign-in. Ask the owner for them.
- "The job was not acquired by Runner" only means that GitHub had no free Mac. Start it again.

## What was decided

### Name and logo
- **D.Raft** is the owner's idea. A raft is sticks tied together that gets your idea across, and D + raft spells "draft". Texts in the app may play with raft and draft.
- The logo is a raft whose sail is a red D with a simple camera cut out of it (`design/logo.svg`, also the app icon). It is always record red. No play button in it.
- Inside the app, the raft appears only in the opening. The welcome page and Settings show just the name: red D, other letters black or white, five calm waves (`design/text-logos/2-afloat-refined-light.svg`).
- The dot in the name has the same space to the D as to the R.
- Older logo ideas stay in `design/logo-options/` and `design/text-logos/`. The owner wants to keep them.

### Colors, font, icons
- Black `#161616`, off-white `#f4f4f2`, record red `#e8352b`. In the drawings, red marks the camera and nothing else. In the app it is only an accent, never a page background.
- No choice of colors in Settings. It was there and was removed on purpose. Light, dark and system stay.
- The font is Allo in several styles. Don't change it.
- The navigation bar has custom solid icons and no text labels.

### Opening and first questions
- Opening: everything fades in from top to bottom, and "Tap anywhere to continue" comes last, with a tap icon on its left. No blur on the way in. After the tap, the words leave one by one and one big wave carries the raft away.
- Welcome page: "Rough draft. / Smooth sailing." and "Turn a few words into a moving storyboard, and film day goes your way." This page keeps its blurred entrance. The two pages differ on purpose.
- Three questions: name, role, video shape. Then Projects opens. A page to describe the first shot was removed.

### Pages
- A new project starts from a text field on the navigation bar, only on Projects (`tabViewBottomAccessory` from iOS 26.1, a copy of it before that).
- Captions in a storyboard are the editor's own words. The two example projects are marked "Example" until a shot is added.
- Nothing may be left out of a drawing silently. The shot page shows the words, later changes and what is not drawn yet.
- A storyboard or a single shot can be deleted with a trash button or by pressing and holding it. The app always asks first.
- Settings: few rows and a lot of space. Every row has a solid icon, its value and a menu. No explaining sentences. "Delete all data" is below the name, with a red trash icon.

### Reading the words
- Exact film terms always win. Apple Intelligence (iOS 26 or later) only decides words that stay unclear, counts people and splits a paragraph into shots. It has to quote the words behind each choice. It never draws.
- "Continuous shot" means one take without a cut.
- Walking people stay in the picture: if no camera move is stated and someone walks, seen from the side or from above, the camera goes along. The only exception is "static" together with "from the side".

### Shot suggestions
- Off by default, switched on in Settings. They come from film theory, such as a low angle that makes someone look powerful.
- The person's own words come first. Suggestions are only offers, and each one can be undone. Say "often feels", because studies on camera angles disagree.

## Making the drawings better

The rules are written and tested by hand. "Training" means adding rules, not training an AI model. Say so if it comes up.

One round: write 100 film sentences that were never tried, count how many are fully drawn, look at every picture, read "How to film it", fix, and run all older sentences again. The next list is number 24. The last round ended on 2026-12-27, and a new one starts only when the owner asks.

Result on 2026-12-27: 2,256 of 2,391 sentences are fully drawn. Still drawn wrong:
- Children who draw on a sidewalk get a blackboard.
- When a doctor talks to a worried couple, the doctor looks worried too.
- A drone over a couple is taken for the camera.
- A dog that chases its tail just runs.
- The inside of a bus looks like a hallway.
- Pouring wine shows no bottle.
- "Wide smile" is read as a wide shot, and "high school" as a high angle.

## What is open

- **Never tried on a real iPhone:** voice, Apple Intelligence, and how smoothly it moves. A crowd moves less smoothly than one person.
- **Quick add** is only in the design so far: press the Action button, say a shot, see it on a card, without opening the app. The owner wants to keep it. It needs an App Intent with `AudioRecordingIntent`, a Live Activity while recording, and a result snippet. Try it on a real iPhone first.
- **Before the App Store:** check whether the name D.Raft is free as a trademark. Idea for the listing: "D.Raft: Moving Storyboards".
- **Getting it on an iPhone:** with a Mac, follow README.md. Without one, the free installers for Windows failed on 2026-12-27, because Apple had changed its sign-in two days before (error -20970). Check the news before you give steps: [AltStore](https://github.com/altstoreio/AltStore/issues/1924), [iloader](https://github.com/nab138/iloader/releases). Many failed tries can lock an Apple Account. The paid way is Apple's developer membership with TestFlight.
