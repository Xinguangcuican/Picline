import AppKit
import XCTest
@testable import Tendedero

/// When the line tucks back up once the pointer is no longer on it.
final class RetractTests: XCTestCase {
    // MARK: Leaving

    /// Hovering the top edge and leaving again: the line goes shortly after.
    func testHoverThenLeaveHidesAfterTheShortDelay() {
        let leave = RetractPolicy.leaveDelay
        XCTAssertLessThan(leave, 0.5, "leaving must be quicker than the old half second")
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: false,
                                              empty: false, awayFor: leave - 0.01), .wait)
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: false,
                                              empty: false, awayFor: leave), .hide)
    }

    /// Lingering on the line keeps it down, however long the pointer rests.
    func testRestingOnTheLineKeepsIt() {
        XCTAssertEqual(RetractPolicy.decision(inside: true, holding: false, peeking: false,
                                              empty: false, awayFor: 10), .stay)
    }

    /// Dragging, an open context menu or a held press all keep it down too.
    func testHeldInteractionKeepsIt() {
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: true, peeking: false,
                                              empty: false, awayFor: 10), .stay)
    }

    // MARK: Capture peek

    /// A new capture peeks on its own, for 1.5 s since 0.3.7 (was 2.15 s).
    func testPeekIsBounded() {
        XCTAssertEqual(RetractPolicy.peekDuration, 1.5, accuracy: 0.001)
        XCTAssertLessThanOrEqual(RetractPolicy.peekDuration, 2.2)
        XCTAssertGreaterThanOrEqual(RetractPolicy.peekDuration, 1.5)
    }

    /// During the peek with the pointer away, the line waits...
    func testPeekWaitsWhileThePointerIsAway() {
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: true,
                                              empty: false, awayFor: 5), .wait)
    }

    /// ...and goes on the very frame the peek ends, because the away clock was
    /// already running under it. No extra leave delay on top.
    func testPeekEndsWithoutAnExtraGracePeriod() {
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: false,
                                              empty: false, awayFor: RetractPolicy.peekDuration), .hide)
    }

    /// Once the pointer has been on the line the peek is cancelled, so leaving
    /// after a click or a preview starts the ordinary short delay.
    func testInteractionTakesOverFromThePeek() {
        // Simulated with the same decision inputs the tick uses once the peek
        // is cleared: away for less than the leave delay is still a wait...
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: false,
                                              empty: false, awayFor: 0.05), .wait)
        // ...and the old 2.5 s peek is gone from the constants.
        XCTAssertLessThan(RetractPolicy.peekDuration, 2.5)
    }

    // MARK: Empty line

    func testEmptyLineGoesOnTheSameFrame() {
        XCTAssertEqual(RetractPolicy.decision(inside: false, holding: false, peeking: false,
                                              empty: true, awayFor: 0), .hide)
    }

    // MARK: Keep zone

    private let screen = NSRect(x: 0, y: 0, width: 1920, height: 1080)
    private let bar: CGFloat = 37
    private let panel = NSRect(x: 0, y: 1043 - 210, width: 1920, height: 210)

    private func zone(cards: [NSRect]) -> KeepZone {
        KeepZone.make(screen: screen, menuBarHeight: bar, panel: panel,
                      cards: cards, ropeDepth: 52)
    }

    func testMenuBarRopeAndCardsAreInside() {
        let zone = zone(cards: [NSRect(x: 885, y: 850, width: 150, height: 150)])
        XCTAssertTrue(zone.contains(NSPoint(x: 960, y: 1060)), "menu bar")
        XCTAssertTrue(zone.contains(NSPoint(x: 30, y: 1060)), "menu bar away from the notch")
        XCTAssertTrue(zone.contains(NSPoint(x: 100, y: 1010)), "rope strip")
        XCTAssertTrue(zone.contains(NSPoint(x: 960, y: 925)), "card")
        XCTAssertTrue(zone.contains(NSPoint(x: 880, y: 925)), "card margin")
    }

    /// The old zone stretched full width from the bottom of the cards to the
    /// top edge, so a browser toolbar beside the cards held the line open.
    func testBesideTheCardsBelowTheRopeIsOutside() {
        let zone = zone(cards: [NSRect(x: 885, y: 850, width: 150, height: 150)])
        XCTAssertFalse(zone.contains(NSPoint(x: 200, y: 950)), "beside the card, below the rope")
        XCTAssertFalse(zone.contains(NSPoint(x: 200, y: 925)), "beside the card at card height")
    }

    /// The rope itself is drawn from edge to edge, so the strip that carries
    /// it stays inside across the whole width.
    func testTheRopeStripSpansTheScreen() {
        let zone = zone(cards: [NSRect(x: 885, y: 850, width: 150, height: 150)])
        XCTAssertTrue(zone.contains(NSPoint(x: 200, y: 1010)))
        XCTAssertTrue(zone.contains(NSPoint(x: 1700, y: 1010)))
    }

    func testBelowTheRopeBetweenCardsIsOutside() {
        let zone = zone(cards: [NSRect(x: 300, y: 850, width: 150, height: 150),
                                NSRect(x: 1400, y: 850, width: 150, height: 150)])
        XCTAssertFalse(zone.contains(NSPoint(x: 900, y: 950)), "gap between cards below the rope")
        XCTAssertTrue(zone.contains(NSPoint(x: 375, y: 925)), "left card")
        XCTAssertTrue(zone.contains(NSPoint(x: 1475, y: 925)), "right card")
    }

    func testPointerBelowTheLineIsOutside() {
        let zone = zone(cards: [NSRect(x: 885, y: 850, width: 150, height: 150)])
        XCTAssertFalse(zone.contains(NSPoint(x: 960, y: 700)))
    }
}
