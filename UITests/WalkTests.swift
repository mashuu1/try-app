import XCTest

/// A robot that uses the whole app once, like someone who opens it for the first time.
final class WalkTests: XCTestCase {
    @MainActor private var app: XCUIApplication { XCUIApplication() }

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor private func start(_ screen: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-demo", "-screen", screen]
        app.launch()
    }

    @MainActor private func see(_ element: XCUIElement, _ what: String, seconds: TimeInterval = 12) {
        XCTAssertTrue(element.waitForExistence(timeout: seconds), "\(what) is missing on this page: " + texts())
    }

    /// What the page shows instead, to understand a failure without a picture.
    @MainActor private func texts() -> String {
        let all = app.staticTexts.allElementsBoundByIndex.prefix(14).map { $0.label } + app.buttons.allElementsBoundByIndex.prefix(24).map { "[" + $0.label + "]" }
        return all.joined(separator: " | ")
    }

    @MainActor private func picture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Everything someone has to tap or read must be on the screen, and not cut off at its sides.
    @MainActor private func fits(_ elements: [XCUIElement]) {
        let screen = app.frame
        for element in elements {
            let frame = element.frame
            XCTAssertTrue(frame.minX >= screen.minX - 1 && frame.maxX <= screen.maxX + 1 && frame.width > 0, "\(element.label) is cut off: \(frame)")
        }
    }

    @MainActor func testFirstMinute() {
        start("opening")
        let opening = app.buttons["D.Raft. Tap to continue"]
        see(opening, "The opening")
        sleep(3)
        picture("1-opening")
        opening.tap()
        let begin = app.buttons["Get started"]
        see(begin, "“Get started”")
        sleep(3)
        picture("2-welcome")
        fits([begin, app.staticTexts["No account needed"]])
        begin.tap()

        let name = app.textFields["Your name"]
        see(name, "The name question")
        name.tap()
        name.typeText("my")
        picture("3-name")
        let onward = app.buttons["Continue"]
        XCTAssertTrue(onward.isHittable, "“Continue” can’t be tapped: \(onward.frame), keyboard \(app.keyboards.firstMatch.frame)")
        onward.tap()

        let film = app.buttons.matching(NSPredicate(format: "label CONTAINS 'I film'")).firstMatch
        see(film, "The second question")
        picture("4-role")
        film.tap()
        let tall = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Vertical'")).firstMatch
        see(tall, "The third question")
        sleep(1)
        picture("5-shape")
        tall.tap()
        see(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Garden scene'")).firstMatch, "The example project")
        picture("6-projects")
    }

    @MainActor func testMakingAStoryboard() {
        start("projects")
        let bar = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Name your new project'")).firstMatch
        let field = app.textFields["Name your new project"]
        see(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Garden scene'")).firstMatch, "The example project")
        if bar.waitForExistence(timeout: 5) { bar.tap() }
        see(field, "The field for a new project")
        if !app.keyboards.firstMatch.waitForExistence(timeout: 5) { field.tap() }
        picture("naming")
        field.typeText("My film\n")

        let words = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Shot description'")).firstMatch
        see(words, "The description field")
        words.tap()
        words.typeText("Wide shot, she walks in, pan right. Cut to a close-up, she cries")
        let add = app.buttons["Add 2 shots to My film"]
        see(add, "The button for two shots")
        picture("describe")
        if !add.isHittable { app.swipeUp() }
        add.tap()

        let first = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Shot 1'")).firstMatch
        see(first, "The first panel")
        sleep(1)
        picture("storyboard")
        first.tap()
        let next = app.buttons["Next shot"]
        see(next, "“Next shot”")
        sleep(2)
        picture("shot")
        let change = app.textFields["Slower, from a lower angle"]
        if !change.isHittable { app.swipeUp() }
        see(change, "The field that changes a shot")
        change.tap()
        change.typeText("slower\n")
        see(app.staticTexts["Changed: slower"], "The change")
        app.swipeUp()
        sleep(1)
        picture("shot-lower")
        next.tap()
        see(app.staticTexts["Shot 2 of 2"], "The second shot")
        app.buttons["Delete this shot"].tap()
        see(app.alerts.staticTexts["Delete shot 2?"], "The question before deleting")
        picture("question")
        app.alerts.buttons["Delete"].tap()
        see(first, "The storyboard after deleting")
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Shot 2'")).firstMatch.exists)
    }

    @MainActor func testSettingsAndSending() {
        start("settings")
        let look = app.buttons["Appearance"]
        see(look, "“Appearance”")
        picture("settings")
        look.tap()
        let dark = app.buttons["Dark"]
        see(dark, "The menu")
        dark.tap()
        sleep(1)
        picture("settings-dark")
        let tips = app.switches["Shot suggestions"]
        see(tips, "The switch for suggestions")
        fits([look, tips])

        app.terminate()
        start("tips")
        see(app.staticTexts["What this shot says"], "The suggestions")
        sleep(2)
        picture("suggestions")

        app.terminate()
        start("send")
        see(app.buttons["Send video"], "The finished video", seconds: 180)
        picture("send")
    }
}
