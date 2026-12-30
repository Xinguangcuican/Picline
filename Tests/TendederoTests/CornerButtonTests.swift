import AppKit
import XCTest
@testable import Tendedero

/// The two corner buttons on every photo: preview in the top left, the way
/// out in the top right. The drawing lives in PeggedView and the clicks in
/// GrabView; this pins down the rectangles both of them agree on.
final class CornerButtonTests: XCTestCase {
    private let card = CGRect(x: 0, y: 0, width: 150, height: 104)

    private func control(_ x: CGFloat, _ y: CGFloat, flipped: Bool = false) -> CardControl? {
        GrabView.control(at: NSPoint(x: x, y: y), in: card, flipped: flipped)
    }

    func testTopLeftIsPreview() {
        XCTAssertEqual(control(8, card.height - 8), .preview)
        XCTAssertEqual(control(13, card.height - 13), .preview)
    }

    func testTopRightIsTheWayOut() {
        XCTAssertEqual(control(card.width - 8, card.height - 8), .discard)
        XCTAssertEqual(control(card.width - 13, card.height - 13), .discard)
    }

    func testTheMiddleAndBottomCornersAreJustPhoto() {
        XCTAssertNil(control(card.midX, card.midY))
        XCTAssertNil(control(8, 8))
        XCTAssertNil(control(card.width - 8, 8))
    }

    /// A flipped view (origin at the top) agrees with an unflipped one.
    func testFlippedCoordinatesMatch() {
        XCTAssertEqual(control(8, 8, flipped: true), .preview)
        XCTAssertEqual(control(card.width - 8, 8, flipped: true), .discard)
        XCTAssertNil(control(8, card.height - 8, flipped: true))
    }

    /// A very narrow photo gives each button half the width rather than
    /// letting one rectangle swallow the other.
    func testNarrowCardSplitsInHalf() {
        let narrow = CGRect(x: 0, y: 0, width: 30, height: 104)
        XCTAssertEqual(GrabView.control(at: NSPoint(x: 5, y: 96), in: narrow, flipped: false), .preview)
        XCTAssertEqual(GrabView.control(at: NSPoint(x: 25, y: 96), in: narrow, flipped: false), .discard)
        XCTAssertNil(GrabView.control(at: NSPoint(x: 15, y: 50), in: narrow, flipped: false))
    }

    /// A card reporting its pointer left must not wipe out a hover that has
    /// already moved on to the next card.
    @MainActor
    func testHoverBelongsToOneCardAtATime() {
        let suite = "captureline.corner-tests.\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let line = Line(defaults: defaults)
        let first = UUID(), second = UUID()
        line.hoverControl(.preview, for: first)
        XCTAssertEqual(line.controlHover, ControlHover(card: first, control: .preview))
        line.hoverControl(.discard, for: second)
        line.hoverControl(nil, for: first)
        XCTAssertEqual(line.controlHover, ControlHover(card: second, control: .discard))
        line.hoverControl(nil, for: second)
        XCTAssertNil(line.controlHover)
    }
}
