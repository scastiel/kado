import XCTest

/// Exercise the two direct entry points on disposable, disk-backed stores.
final class ActiveHabitDeletionTests: KadoUITestCase {
    @MainActor
    func testCancellingTodayDeleteKeepsTheSameProgress() {
        let app = launchApp(seedProduction: true, seedForScreenshots: true)
        waitForTodayRows(in: app)
        let row = waterRow(in: app)
        scrollClearOfTabBar(row, in: app)
        let id = row.identifier
        let progress = todayRows(in: app).matching(NSPredicate(
            format: "identifier == %@ AND value BEGINSWITH %@", id, "5 of 8"
        )).firstMatch
        XCTAssertTrue(progress.waitForExistence(timeout: 5))

        openRowDelete(row, in: app)
        let alert = deletionAlert(in: app)
        capture(app, "today-delete-confirmation")
        alert.buttons["Cancel"].firstMatch.tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        XCTAssertTrue(row.exists)
        XCTAssertTrue(progress.waitForExistence(timeout: 5))
        capture(app, "today-delete-cancelled")
    }

    // Keep one context menu per test. On iOS 27 each interaction with
    // an open menu can consume a minute of the 180-second allowance.
    @MainActor
    func testTodayDeletePersistsWithoutArchiving() {
        let app = launchApp(seedProduction: true, seedForScreenshots: true)
        waitForTodayRows(in: app)
        let row = waterRow(in: app)
        scrollClearOfTabBar(row, in: app)
        let id = row.identifier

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
        let app = launchApp(seedProduction: true, seedForScreenshots: true)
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
            // Read the name from the detail, never the sidebar's static text.
            openDetailDelete(in: app)
            let next = deletionAlert(named: "Morning meditation", in: app)
            next.buttons["Cancel"].firstMatch.tap()
            XCTAssertTrue(next.waitForNonExistence(timeout: 5))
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
        app.terminate()
        let reopened = launchApp(resetState: false)
        XCTAssertTrue(reopened.buttons["Create your first habit"].firstMatch.waitForExistence(timeout: 10))
        XCTAssertFalse(todayRows(in: reopened).firstMatch.exists)
    }

    @MainActor
    func testArchivedDetailDeleteInFrenchCanBeCancelledThenConfirmed() {
        let app = launchApp(seedProduction: true, language: "fr", locale: "fr_FR", archiveFirstHabit: true)
        waitForTodayRows(in: app)
        tapTab(.settings, in: app)
        let entry = app.descendants(matching: .any)[AccessibilityID.Settings.archivedRow].firstMatch
        scrollTo(entry, in: app)
        entry.tap()
        let row = elements(withIdentifierPrefix: AccessibilityID.Archived.rowPrefix, in: app).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.tap()
        let unarchive = app.buttons[AccessibilityID.HabitDetail.unarchiveButton].firstMatch
        for cancel in [true, false] {
            XCTAssertTrue(unarchive.waitForExistence(timeout: 5))
            openDetailDelete(in: app, french: true)
            let alert = app.alerts.firstMatch
            XCTAssertTrue(alert.waitForExistence(timeout: 5))
            XCTAssertTrue(alert.staticTexts["Supprimer « Salle de sport » ?"].exists)
            XCTAssertTrue(alert.staticTexts["L'habitude et tout son historique seront supprimés définitivement. Cette action est irréversible."].exists)
            let confirm = alert.buttons[AccessibilityID.HabitDetail.deleteConfirmButton].firstMatch
            XCTAssertEqual(confirm.label, "Supprimer")
            if cancel {
                alert.buttons["Annuler"].firstMatch.tap()
            } else {
                confirm.tap()
            }
            XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
        }
        XCTAssertTrue(app.staticTexts["Aucune habitude archivée"].firstMatch.waitForExistence(timeout: 10))
        XCTAssertFalse(row.exists)
    }

    @MainActor
    private func openDetailDelete(in app: XCUIApplication, french: Bool = false) {
        let delete = app.buttons[AccessibilityID.HabitDetail.deleteButton].firstMatch
        if delete.exists && delete.isHittable {
            delete.tap()
            return
        }

        // SwiftUI's secondary toolbar actions live under the system More
        // button on iPhone. The OS may expose its UIKit menu items by
        // label rather than carrying SwiftUI's button identifier through.
        let more = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "More", "Plus")).firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        more.tap()
        capture(app, "active-detail-menu")

        let menuDelete = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier == %@ OR label == %@",
            AccessibilityID.HabitDetail.deleteButton, french ? "Supprimer" : "Delete"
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
