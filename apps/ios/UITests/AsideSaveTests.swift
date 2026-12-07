import XCTest

final class AsideSaveTests: XCTestCase {
    @MainActor
    func testSaveAndBackFromNestedAside() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-advancedUI", "YES", "-AppleLanguages", "(en)"]
        app.launch()

        let sectionTitle = "Ta den rolige veien"
        let asideTitle = "I felt"
        openStarterSection(in: app, title: sectionTitle)
        app.staticTexts[asideTitle].tap()
        let editContent = app.staticTexts["Edit content"]
        XCTAssertTrue(editContent.waitForExistence(timeout: 10))
        editContent.tap()

        let field = app.webViews.firstMatch.textViews.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        let contentMarker = "Saved aside body"
        field.tap()
        field.typeText(contentMarker)
        let editorBar = app.navigationBars["Content"]
        editorBar.buttons["Save"].tap()
        editorBar.buttons["Back"].tap()
        XCTAssertTrue(editContent.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Saved locally to SQLite."].waitForExistence(timeout: 10))

        let heading = app.textFields["Heading (optional)"]
        XCTAssertTrue(heading.exists)
        heading.tap()
        heading.typeText(" updated")
        let asideBar = app.navigationBars.element(boundBy: 0)
        asideBar.buttons["Save"].tap()
        asideBar.buttons["Back"].tap()
        XCTAssertTrue(app.navigationBars[sectionTitle].waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        openStarterSection(in: app, title: sectionTitle)
        let updatedAside = app.staticTexts["\(asideTitle) updated"]
        XCTAssertTrue(updatedAside.waitForExistence(timeout: 10))
        updatedAside.tap()
        XCTAssertTrue(editContent.waitForExistence(timeout: 10))
        editContent.tap()
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        XCTAssertTrue((field.value as? String)?.contains(contentMarker) == true)
    }

    @MainActor
    private func openStarterSection(in app: XCUIApplication, title: String) {
        let home = app.staticTexts["Hjem"]
        XCTAssertTrue(home.waitForExistence(timeout: 20))
        home.tap()
        let section = app.staticTexts[title]
        if !section.isHittable { app.swipeUp() }
        XCTAssertTrue(section.waitForExistence(timeout: 10))
        section.tap()
    }
}
