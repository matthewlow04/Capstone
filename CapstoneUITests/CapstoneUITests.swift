//
//  CapstoneUITests.swift
//  CapstoneUITests
//
//  Created by Matthew Low on 2026-11-26.
//

import XCTest

final class CapstoneUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testSwitchesBetweenControlAndMissions() {
        let app = XCUIApplication()
        app.launch()

        let control = app.buttons["Control"]
        let missions = app.buttons["Missions"]

        XCTAssertTrue(control.waitForExistence(timeout: 5))
        XCTAssertTrue(control.isSelected)
        XCTAssertFalse(missions.isSelected)

        missions.tap()
        XCTAssertTrue(missions.isSelected)
        XCTAssertFalse(control.isSelected)

        control.tap()
        XCTAssertTrue(control.isSelected)
        XCTAssertFalse(missions.isSelected)
    }

    @MainActor
    func testMissionsPeriodFilterAndDetail() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["Missions"].tap()

        XCTAssertTrue(app.staticTexts["Collected in November"].waitForExistence(timeout: 5))
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Missions overview"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["Week"].tap()
        XCTAssertTrue(app.staticTexts["Collected this week"].exists)

        app.buttons["Filter missions"].tap()
        app.buttons["Aborted"].tap()
        XCTAssertTrue(app.buttons["mission-1"].waitForNonExistence(timeout: 5))
        app.buttons["mission-3"].tap()

        XCTAssertTrue(app.staticTexts["Sunnyside Beach"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["What was collected"].exists)
        XCTAssertTrue(app.buttons["Back to Missions"].exists)

        let detailScreenshot = XCTAttachment(screenshot: app.screenshot())
        detailScreenshot.name = "Sunnyside Beach mission details"
        detailScreenshot.lifetime = .keepAlways
        add(detailScreenshot)

        let scrollView = app.scrollViews.firstMatch
        scrollView.swipeUp()
        XCTAssertTrue(app.staticTexts["9 events"].exists)
        app.buttons["Garbage collected"].tap()
        XCTAssertTrue(app.staticTexts["6 items collected"].waitForExistence(timeout: 5))
        app.buttons["All events"].tap()
        XCTAssertTrue(app.staticTexts["9 events"].waitForExistence(timeout: 5))

        scrollView.swipeDown()
        app.buttons["Back to Missions"].tap()
        XCTAssertTrue(app.buttons["mission-3"].waitForExistence(timeout: 5))

        app.buttons["Filter missions"].tap()
        app.buttons["Returned"].tap()
        app.buttons["mission-2"].tap()
        XCTAssertTrue(app.staticTexts["Marina Basin"].waitForExistence(timeout: 5))
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.staticTexts["45 events"].exists)
        app.scrollViews.firstMatch.swipeDown()
        app.buttons["Back to Missions"].tap()

        app.buttons["Filter missions"].tap()
        app.buttons["Completed"].tap()
        app.buttons["mission-1"].tap()
        XCTAssertTrue(app.staticTexts["Harbourfront West sweep"].waitForExistence(timeout: 5))
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(app.staticTexts["34 events"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
