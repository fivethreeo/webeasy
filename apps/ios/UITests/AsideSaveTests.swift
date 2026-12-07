import XCTest

final class AsideSaveTests: XCTestCase {
    @MainActor
    func testSaveAndBackFromNestedAside() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)"]
        app.launch()

        let sectionTitle = "Ta den rolige veien"
        let asideTitle = "I felt"
        app.tabBars.buttons["Settings"].tap()
        app.buttons["Advanced"].tap()
        app.tabBars.buttons["Pages"].tap()
        openStarterSection(in: app)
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
        openStarterSection(in: app)
        let updatedAside = app.staticTexts["\(asideTitle) updated"]
        XCTAssertTrue(updatedAside.waitForExistence(timeout: 10))
        updatedAside.tap()
        XCTAssertTrue(editContent.waitForExistence(timeout: 10))
        editContent.tap()
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        XCTAssertTrue((field.value as? String)?.contains(contentMarker) == true)
    }

    @MainActor
    private func openStarterSection(in app: XCUIApplication) {
        let home = app.descendants(matching: .any)["page-1a051add-64c4-481c-b489-237aa50ec186"].firstMatch
        XCTAssertTrue(home.waitForExistence(timeout: 20))
        home.tap()
        XCTAssertTrue(app.navigationBars["Små reiser, nøye lagt merke til."].waitForExistence(timeout: 10))
        let section = app.descendants(matching: .any)["section-cd1c30e6-38a2-54c3-9c71-90151a270a64"].firstMatch
        for _ in 0..<4 where !section.exists || !section.isHittable { app.swipeUp() }
        XCTAssertTrue(section.isHittable, app.debugDescription)
        section.tap()
    }
}
