import Foundation

/// When the line gives way once the pointer is no longer on it. Every rule
/// that governs putting the line back up lives here so the three moments the
/// user cares about can be checked without a screen: hovering the top edge and
/// leaving, lingering on the line and leaving, and clicking or previewing a
/// photo and moving away.
enum RetractPolicy {
    /// How long the pointer may be away from the line before it tucks up.
    /// Short enough to feel immediate, long enough that grazing the edge of a
    /// card on the way somewhere else does not flicker the line.
    static let leaveDelay: TimeInterval = 0.2

    /// How long a new capture shows itself when the pointer is elsewhere.
    /// The same clock used for leaving starts at the same moment, so once a
    /// peek ends with the pointer still away the line goes on that very frame
    /// instead of waiting out another grace period. Shortened from 2.5 s to
    /// 1.5 s and then to 1.0 s in 0.3.7: just long enough to notice a picture
    /// arrived, short enough not to get in the way.
    static let peekDuration: TimeInterval = 1.0

    enum Decision: Equatable {
        case stay
        case wait
        case hide
    }

    static func decision(inside: Bool, holding: Bool, peeking: Bool, empty: Bool,
                         awayFor: TimeInterval) -> Decision {
        if inside || holding { return .stay }
        if peeking { return .wait }
        if empty { return .hide }
        return awayFor >= leaveDelay ? .hide : .wait
    }
}

/// The part of a screen that counts as "on the line": the menu bar, the rope
/// strip under it, and the cards themselves. Everything else — a browser
/// toolbar or a page at the same height beside the cards — is not the line,
/// so the pointer there lets the line go instead of holding it open.
struct KeepZone {
    let pieces: [NSRect]

    func contains(_ point: NSPoint) -> Bool {
        pieces.contains { NSMouseInRect(point, $0, false) }
    }

    /// `cards` is in screen coordinates. `ropeDepth` is how far below the
    /// panel's top edge the sagging rope is drawn, plus a little slack.
    static func make(screen: NSRect, menuBarHeight: CGFloat, panel: NSRect,
                     cards: [NSRect], ropeDepth: CGFloat) -> KeepZone {
        var pieces: [NSRect] = []
        if menuBarHeight > 0 {
            pieces.append(NSRect(x: screen.minX, y: screen.maxY - menuBarHeight,
                                 width: screen.width, height: menuBarHeight))
        }
        let rope = NSRect(x: panel.minX, y: panel.maxY - ropeDepth,
                          width: panel.width, height: ropeDepth)
        if rope.width > 0, rope.height > 0 { pieces.append(rope) }
        for card in cards where card.width > 0 && card.height > 0 {
            pieces.append(card.insetBy(dx: -12, dy: -12))
        }
        return KeepZone(pieces: pieces)
    }
}
