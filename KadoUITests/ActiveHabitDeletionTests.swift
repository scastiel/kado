import XCTest

/// Exercise the two direct entry points on disposable, disk-backed stores.
final class ActiveHabitDeletionTests: KadoUITestCase {
    @MainActor
    func testTodayDeleteCanBeCancelledAndConfirmedWithoutArchiving() {
        let app = launchApp(seedProduction: true)
        waitForTodayRows(in: app)
        let row = waterRow(in: app)
        scrollClearOfTabBar(row, in: app)
        let id = row.identifier
        let value = row.value as? String

        openRowDelete(row, in: app)
        let alert = deletionAlert(in: app)
        capture(app, "today-delete-confirmation")
        alert.buttons["Cancel"].firstMatch.tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        XCTAssertTrue(row.exists)
        XCTAssertEqual(row.value as? String, value)
        capture(app, "today-delete-cancelled")

        openRowDelete(row, in: app)
        let confirm = deletionAlert(in: app).buttons[AccessibilityID.Today.deleteConfirmButton].firstMatch
        XCTAssertTrue(confirm.exists)
        confirm.tap()
        XCTAssertTrue(row.waitForNonExistence(timeout: 10))
        waitForTodayRows(in: app)
        capture(app, "today-after-direct-delete")

        app.terminate()
        let reopened = launchApp(resetState: false)
        waitForTodayRows(in: reopened)
        XCTAssertFalse(reopened.descendants(matching: .any)[id].firstMatch.exists)
        tapTab(.settings, in: reopened)
        let archived = reopened.descendants(matching: .any)[AccessibilityID.Settings.archivedRow].firstMatch
        scrollTo(archived, in: reopened)
        archived.tap()
        XCTAssertTrue(reopened.staticTexts["No archived habits"].firstMatch.waitForExistence(timeout: 10),
                      "Direct Delete must not silently archive the habit instead.")
    }

    @MainActor
    func testActiveDetailDeleteReturnsToTodayOrSelectsAnotherHabit() {
        let app = launchApp(seedProduction: true)
        waitForTodayRows(in: app)
        let score = app.buttons[AccessibilityID.HabitDetail.scoreCard].firstMatch
        let split = score.waitForExistence(timeout: 3)
        let row = waterRow(in: app)
        scrollClearOfTabBar(row, in: app)
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.5)).tap()
        let counter = app.buttons[AccessibilityID.HabitDetail.quickLogIncrement].firstMatch
        XCTAssertTrue(counter.waitForExistence(timeout: 10))

        openDetailDelete(in: app)
        let alert = deletionAlert(in: app)
        capture(app, "active-detail-delete-confirmation")
        let confirm = alert.buttons[AccessibilityID.HabitDetail.deleteConfirmButton].firstMatch
        XCTAssertTrue(confirm.exists)
        confirm.tap()

        waitForTodayRows(in: app)
        XCTAssertTrue(todayRows(in: app).firstMatch.isHittable)
        XCTAssertTrue(row.waitForNonExistence(timeout: 10))
        XCTAssertTrue(counter.waitForNonExistence(timeout: 10))
        if split {
            XCTAssertTrue(score.waitForExistence(timeout: 5), "Select a remaining habit in the detail column.")
        } else {
            XCTAssertFalse(score.exists, "Pop the deleted habit's detail on iPhone.")
        }
        capture(app, "active-detail-after-delete")
    }

    @MainActor
    func testDeletingTheLastHabitShowsEmptyToday() {
        let app = launchApp()
        let empty = app.buttons["Create your first habit"].firstMatch
        XCTAssertTrue(empty.waitForExistence(timeout: 10))
        createHabit(named: "Only habit", in: app)
        waitForTodayRows(in: app)
        let row = todayRows(in: app).firstMatch
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.5)).tap()
        let score = app.buttons[AccessibilityID.HabitDetail.scoreCard].firstMatch
        XCTAssertTrue(score.waitForExistence(timeout: 10))

        openDetailDelete(in: app)
        let confirm = deletionAlert(named: "Only habit", in: app)
            .buttons[AccessibilityID.HabitDetail.deleteConfirmButton].firstMatch
        XCTAssertTrue(confirm.exists)
        confirm.tap()
        XCTAssertTrue(empty.waitForExistence(timeout: 10))
        XCTAssertTrue(empty.isHittable)
        XCTAssertFalse(row.exists)
        XCTAssertFalse(score.exists)
        capture(app, "last-habit-deleted")
    }

    @MainActor
    private func openDetailDelete(in app: XCUIApplication) {
        let delete = app.buttons[AccessibilityID.HabitDetail.deleteButton].firstMatch
        if delete.exists && delete.isHittable {
            delete.tap()
            return
        }

        // SwiftUI's secondary toolbar actions live under the system More
        // button on iPhone. The OS may expose its UIKit menu items by
        // label rather than carrying SwiftUI's button identifier through.
        // Our test launches in English. Do not select any other action.
        let more = app.buttons["More"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        more.tap()
        capture(app, "active-detail-menu")

        let menuDelete = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier == %@ OR label == %@",
            AccessibilityID.HabitDetail.deleteButton, "Delete"
        )).firstMatch
        guard menuDelete.waitForExistence(timeout: 5), menuDelete.isHittable else {
            // Retain the actual menu hierarchy even where the provider
            // cannot download the raw xcresult bundle's diagnostics.
            print("DETAIL_DELETE_MENU_HIERARCHY: \(app.debugDescription)")
            XCTFail("The detail overflow menu should contain a tappable Delete action.")
            return
        }
        menuDelete.tap()
    }

    @MainActor
    private func waterRow(in app: XCUIApplication) -> XCUIElement {
        todayRows(in: app).matching(NSPredicate(format: "label CONTAINS %@", "Drink water")).firstMatch
    }

    @MainActor
    private func openRowDelete(_ row: XCUIElement, in app: XCUIApplication) {
        row.press(forDuration: 1)
        XCTAssertTrue(app.buttons[AccessibilityID.Today.archiveButton].firstMatch.waitForExistence(timeout: 5))
        let delete = app.buttons[AccessibilityID.Today.deleteButton].firstMatch
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        delete.tap()
    }

    @MainActor
    private func deletionAlert(named name: String = "Drink water", in app: XCUIApplication) -> XCUIElement {
        // UIKit on iOS 27 can expose nested accessibility Buttons
        // for the same alert action. Callers use firstMatch rather than
        // requiring a unique XCTest representation of a visible button.
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        XCTAssertTrue(alert.staticTexts["Delete “\(name)”?"].exists)
        XCTAssertTrue(alert.staticTexts["This permanently deletes the habit and all of its history. This can’t be undone."].exists)
        return alert
    }
}
