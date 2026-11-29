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
    func testManualControlWithoutMap() {
        let app = XCUIApplication()
        app.launch()
        let manual = app.buttons["Manual"]
        let autonomous = app.buttons["Autonomous"]

        XCTAssertTrue(autonomous.waitForExistence(timeout: 5))
        XCTAssertTrue(autonomous.isSelected)
        manual.tap()

        let log = app.buttons["Log detection"]
        XCTAssertTrue(log.waitForExistence(timeout: 5))
        XCTAssertTrue(manual.isSelected)
        XCTAssertFalse(app.buttons["Bow camera"].exists)

        let joystick = app.descendants(matching: .any)["manual-joystick"]
        XCTAssertTrue(joystick.exists)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Manual Control"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let center = joystick.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let right = joystick.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
        center.press(forDuration: 0.05, thenDragTo: right)
        XCTAssertTrue(joystick.exists)

        log.tap()
        let sheetTitle = app.staticTexts["LOG DETECTION · MANUAL"]
        let collected = app.buttons["Collected"]
        let failed = app.buttons["Failed to collect"]
        let accepted = app.buttons["Yes, plastic bottle"]
        let rejected = app.buttons["No, something else"]

        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(collected.isSelected)
        XCTAssertTrue(accepted.isSelected)

        let logScreenshot = XCTAttachment(screenshot: app.screenshot())
        logScreenshot.name = "Detection log sheet"
        logScreenshot.lifetime = .keepAlways
        add(logScreenshot)

        failed.tap()
        app.buttons["Cancel"].tap()
        XCTAssertTrue(log.waitForExistence(timeout: 5))
        log.tap()
        XCTAssertTrue(collected.waitForExistence(timeout: 5))
        XCTAssertTrue(collected.isSelected)

        failed.tap()
        rejected.tap()
        app.buttons["Save to log"].tap()
        let editLog = app.buttons["Edit detection log"]
        XCTAssertTrue(editLog.waitForExistence(timeout: 5))

        app.buttons["Missions"].tap()
        app.buttons["Control"].tap()
        editLog.tap()
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(failed.isSelected)
        XCTAssertTrue(rejected.isSelected)
        app.buttons["Cancel"].tap()

        autonomous.tap()
        XCTAssertTrue(app.buttons["Bow camera"].waitForExistence(timeout: 5))
        XCTAssertTrue(autonomous.isSelected)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
