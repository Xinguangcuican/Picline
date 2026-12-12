import XCTest
@testable import Tendedero

/// Which of the Dock's windows mean "an overview is up". The Dock owns a
/// display-sized window all the time, so size alone is not enough: the level
/// separates the standing backdrop from the overview's own windows.
final class OverviewWindowTests: XCTestCase {
    private let screens = [CGSize(width: 1920, height: 1080), CGSize(width: 1512, height: 982)]
    private let whole = CGSize(width: 1920, height: 1080)

    private func qualifies(layer: Int, _ size: CGSize? = nil) -> Bool {
        Overview.isOverviewWindow(layer: layer, size: size ?? whole, screens: screens)
    }

    /// The backdrop the Dock keeps on every display, open overview or not.
    func testTheStandingBackdropIsNotAnOverview() {
        XCTAssertEqual(Overview.backdropLevel, 20)
        XCTAssertFalse(qualifies(layer: 20))
    }

    /// What the overview adds: unnamed windows one level below the backdrop,
    /// one per display (measured on macOS 15.7).
    func testTheOverviewWindowsBelowTheBackdropAreOne() {
        XCTAssertTrue(qualifies(layer: 18))
        XCTAssertTrue(qualifies(layer: 19))
    }

    func testTheWallpaperIsNotAnOverview() {
        XCTAssertFalse(qualifies(layer: -2147483624))
    }

    /// The Dock's own strip along the bottom is a few dozen points tall.
    func testAStripIsNotAnOverview() {
        XCTAssertFalse(qualifies(layer: 18, CGSize(width: 1920, height: 60)))
    }

    /// The window has to cover a whole display, not merely most of the desktop.
    func testItHasToCoverOneScreenWhole() {
        XCTAssertTrue(qualifies(layer: 18, CGSize(width: 1512, height: 982)))
        XCTAssertFalse(qualifies(layer: 18, CGSize(width: 1512, height: 700)))
        XCTAssertFalse(qualifies(layer: 18, CGSize(width: 900, height: 982)))
    }

    /// "Very nearly": the overview is drawn with a margin on some systems.
    /// Compared against one screen only: a window that misses the bigger
    /// display can still cover the smaller one, and then it does count.
    func testNinetyPercentCounts() {
        let one = [CGSize(width: 1920, height: 1080)]
        XCTAssertTrue(Overview.isOverviewWindow(layer: 18, size: CGSize(width: 1920 * 0.9, height: 1080 * 0.9),
                                                screens: one))
        XCTAssertFalse(Overview.isOverviewWindow(layer: 18, size: CGSize(width: 1920 * 0.89, height: 1080),
                                                 screens: one))
    }

    func testNoScreensMeansNoOverview() {
        XCTAssertFalse(Overview.isOverviewWindow(layer: 18, size: whole, screens: []))
    }
}
