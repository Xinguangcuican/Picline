import AppKit
import AVFoundation
import Combine
import os

let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "local.captureline.preview", category: "line")

/// The two buttons in the corners of a card: preview at the top left, the
/// way out at the top right.
enum CardControl: Equatable {
    case preview
    case discard
}

/// Which corner button the pointer is resting on, so the button under it can
/// lift its shadow while the card stays still.
struct ControlHover: Equatable {
    let card: UUID
    let control: CardControl
}

/// One screenshot hanging on the line.
struct Pegged: Identifiable, Equatable {
    let id = UUID()
    var url: URL
    var thumb: NSImage
    /// Every photo hangs a little crooked, like on a real line.
    let tilt = Double.random(in: -2.5...2.5)
    var falling = false
    /// Still flying in from where it was captured; the card waits hidden.
    var flying = false
    /// A screen recording rather than a screenshot.
    var isRecording: Bool { Tendedero.isRecording(url) }

    static func == (a: Pegged, b: Pegged) -> Bool {
        a.id == b.id && a.falling == b.falling && a.flying == b.flying && a.thumb === b.thumb
    }
}

/// The line itself: what hangs on it and what you can do with each item.
/// The files never move. The line is only a view onto them.
@MainActor
final class Line: ObservableObject {
    @Published private(set) var items: [Pegged] = []
    @Published private(set) var gust = 0
    @Published var copiedID: UUID?
    @Published var draggingID: UUID?
    @Published var pressedID: UUID?
    /// The corner button the pointer is over. Only one at a time: the border
    /// between two cards belongs to neither.
    @Published var controlHover: ControlHover?
    /// Which photos are picked out. One click picks one; shift click takes the
    /// run between the last one picked and this one; command click adds or
    /// removes a single photo.
    @Published private(set) var selection: Set<UUID> = []
    /// Where a shift click measures from: the last photo picked on its own.
    private var anchorID: UUID?
    /// A press inside a group, held back until the button comes up: dragging
    /// a picked-out photo has to carry the whole group, so the group can only
    /// close down into one after a press that did not turn into a drag.
    private var pendingCollapse: UUID?
    /// Whether the line has slid down into view.
    @Published var revealed = false

    /// Set while the first-run greeting is on screen: the empty line then says
    /// not only that a screenshot will hang here, but how to bring the line
    /// back once it slips away again.
    @Published var coaching = false

    /// Set while a picture is being dragged over the line: it then shows the
    /// place the picture will land, so it is clear it can be let go here.
    @Published var catching = false

    /// Card frames in window coordinates, reported by the views. The panel
    /// uses them to only catch clicks over photos and let the rest through.
    var hitRects: [UUID: CGRect] = [:]

    var maxItems = 8
    /// How many photos fit across the screen. With Keep on line set, the
    /// line can hold more, and the rest are reached by scrolling.
    var visibleCount = 8
    /// How far the line is scrolled towards older photos, in points; 0 shows
    /// the newest.
    @Published var scroll: CGFloat = 0

    /// Keep on line, from the menu bar: how many photos the line keeps, or
    /// nil for as many as fit across the screen.
    nonisolated static let keepChoices = [25, 50, 100]
    nonisolated static var keepOnLine: Int? {
        get {
            let n = UserDefaults.standard.integer(forKey: "keepOnLine")
            return keepChoices.contains(n) ? n : nil
        }
        set { UserDefaults.standard.set(newValue ?? 0, forKey: "keepOnLine") }
    }


    var soundOn: Bool {
        get { !UserDefaults.standard.bool(forKey: "soundOff") }
        set { UserDefaults.standard.set(!newValue, forKey: "soundOff") }
    }

    var liveCount: Int { items.filter { !$0.falling }.count }

    private let storeKey = "pegged"
    private let defaults: UserDefaults
    let imageOpener: ImageOpener

    init(defaults: UserDefaults = .standard, imageOpener: ImageOpener? = nil) {
        self.defaults = defaults
        self.imageOpener = imageOpener ?? ImageOpener(defaults: defaults)
        restore()
        scheduleGust()
    }

    // MARK: Choosing several

    /// The button went down on a photo. Shift takes the run from the anchor,
    /// command adds or removes one, a plain press picks this one out — unless
    /// it is already part of a group, which stays as it is for now.
    func press(_ id: UUID, extending: Bool, toggling: Bool) {
        if extending || toggling {
            pendingCollapse = nil
            select(id, extending: extending, toggling: toggling)
            return
        }
        if selection.contains(id), selection.count > 1 {
            pendingCollapse = id
            return
        }
        pendingCollapse = nil
        select(id)
    }

    /// The button came up without a drag: a press inside a group now closes
    /// down to that one photo, the way the Finder does it.
    func settle(_ id: UUID, dragged: Bool) {
        guard let pending = pendingCollapse else { return }
        pendingCollapse = nil
        if !dragged, pending == id { select(id) }
    }

    func select(_ id: UUID, extending: Bool = false, toggling: Bool = false) {
        let live = items.filter { !$0.falling }
        guard let index = live.firstIndex(where: { $0.id == id }) else { return }
        // Shift measures from the photo picked before, and takes everything
        // between the two, this one included.
        if extending, let anchor = anchorID,
           let from = live.firstIndex(where: { $0.id == anchor }) {
            let run = from <= index ? from...index : index...from
            selection = Set(live[run].map(\.id))
            return
        }
        if toggling {
            if selection.contains(id) {
                selection.remove(id)
            } else {
                selection.insert(id)
            }
            anchorID = id
            return
        }
        selection = [id]
        anchorID = id
    }

    func clearSelection() {
        pendingCollapse = nil
        guard !selection.isEmpty || anchorID != nil else { return }
        selection.removeAll()
        anchorID = nil
    }

    /// What an action acts on: the whole group when this photo is part of it,
    /// otherwise just this photo. One rule serves both halves of the menu,
    /// because a plain click leaves exactly one photo picked out — so "do it
    /// to these three" and "do it to this one" are the same sentence.
    func targets(including id: UUID) -> [Pegged] {
        let live = items.filter { !$0.falling }
        guard let hit = live.first(where: { $0.id == id }) else { return [] }
        let chosen = live.filter { selection.contains($0.id) }
        return chosen.count > 1 && chosen.contains(where: { $0.id == id }) ? chosen : [hit]
    }

    /// A drag carries the same thing the menu acts on.
    func dragPayload(including id: UUID) -> [Pegged] {
        targets(including: id)
    }

    // MARK: Rearranging

    /// The photo being carried along the line, and how far it has travelled
    /// from its slot so it stays under the pointer. A press that only moves
    /// sideways rearranges; one that leaves the line carries the files to
    /// another app.
    @Published var sortingID: UUID?
    @Published var sortShift: CGFloat = 0
    /// The width the line is drawn at. The views report it, so the move can
    /// work out where a slot is without asking a window.
    var lineWidth: CGFloat = 0
    /// The order before the carry started. Leaving the line puts it back:
    /// taking a photo away should not silently shuffle the ones left behind.
    private var sortOrigin: [Pegged]?

    func beginSort(_ id: UUID) {
        guard sortOrigin == nil, !items.contains(where: { $0.falling }),
              items.contains(where: { $0.id == id }) else { return }
        sortOrigin = items
        sortingID = id
        sortShift = 0
    }

    /// The pointer has moved: the other cards make room, and this one stays
    /// under the pointer. Everything picked out travels as one block.
    func sort(_ id: UUID, toX x: CGFloat) {
        guard sortingID == id, lineWidth > 0 else { return }
        let moving = targets(including: id)
        guard !moving.isEmpty else { return }
        let movingIDs = Set(moving.map(\.id))
        let rest = items.filter { !movingIDs.contains($0.id) }

        // The block goes before the first card whose centre the pointer has
        // not yet passed.
        var insert = rest.count
        for (i, other) in rest.enumerated() where !other.falling {
            let centre = Layout.x(index: i, count: items.count, width: lineWidth,
                                  visible: visibleCount, scroll: scroll)
            if x < centre { insert = i; break }
        }
        var next = rest
        next.insert(contentsOf: moving, at: min(insert, rest.count))
        if next.map(\.id) != items.map(\.id) {
            items = next
            save()
        }
        if let i = items.firstIndex(where: { $0.id == id }) {
            let slot = Layout.x(index: i, count: items.count, width: lineWidth,
                                visible: visibleCount, scroll: scroll)
            sortShift = x - slot
        }
    }

    /// The button came up. `keeping` is false when the pointer left the line
    /// and the drag went on to another app, in which case the order goes back
    /// to what it was.
    func endSort(_ id: UUID, keeping: Bool) {
        guard sortingID == id else { return }
        if !keeping, let origin = sortOrigin, origin.map(\.id) != items.map(\.id) {
            items = origin
            save()
        }
        sortOrigin = nil
        sortingID = nil
        sortShift = 0
    }

    private func forgetSelection(_ id: UUID) {
        if anchorID == id { anchorID = nil }
        selection.remove(id)
    }

    // MARK: Hanging and dropping

    @discardableResult
    func hang(_ url: URL, quietly: Bool = false, flying: Bool = false, thumbnail: NSImage? = nil) -> UUID? {
        guard !items.contains(where: { $0.url == url && !$0.falling }),
              let thumb = thumbnail ?? makeThumbnail(url) else { return nil }
        var item = Pegged(url: url, thumb: thumb)
        item.flying = flying
        items.append(item)
        scroll = 0
        // A full line lets the oldest photo fall off the far end. Only one: a
        // line hung on a wider screen keeps its length here instead of losing
        // several photos to a single capture.
        if liveCount > maxItems, let oldest = items.first(where: { !$0.falling }) {
            letGo(oldest.id)
        }
        save()
        if !quietly { play("Tink", volume: 0.35) }
        return item.id
    }

    /// The capture has reached the line: the real card takes over.
    func land(_ id: UUID) {
        guard let i = items.firstIndex(where: { $0.id == id }) else { return }
        items[i].flying = false
    }

    /// A capture matched a card already on the line. Nothing new hangs, but
    /// the same sound tells the user the picture did arrive.
    func acknowledgeDuplicate() {
        play("Tink", volume: 0.35)
    }

    /// Called just before a photo starts falling, so the fall can be drawn
    /// over the whole screen.
    var onFall: ((Pegged) -> Void)?

    /// A card reports when the pointer enters or leaves one of its corner
    /// buttons. A leave from a card that is no longer the one hovered must not
    /// wipe out the new one, so it only clears its own.
    func hoverControl(_ control: CardControl?, for id: UUID) {
        if let control {
            controlHover = ControlHover(card: id, control: control)
        } else if controlHover?.card == id {
            controlHover = nil
        }
    }

    func drop(_ id: UUID, quietly: Bool = false) {
        guard let i = items.firstIndex(where: { $0.id == id }), !items[i].falling else { return }
        onFall?(items[i])
        items[i].falling = true
        hitRects[id] = nil
        if controlHover?.card == id { controlHover = nil }
        save()
        if !quietly { play("Pop", volume: 0.25) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.items.removeAll { $0.id == id }
            self?.forgetSelection(id)
        }
    }

    /// "Take everything down": every photo goes the way of its corner cross.
    func clear() {
        clearSelection()
        takeDown(items.filter { !$0.falling })
    }

    /// The photos hung before (left) or after (right) this one.
    func neighbours(of id: UUID, toTheLeft: Bool) -> [Pegged] {
        let live = items.filter { !$0.falling }
        guard let i = live.firstIndex(where: { $0.id == id }) else { return [] }
        return toTheLeft ? Array(live[..<i]) : Array(live[(i + 1)...])
    }

    /// Takes down everything on one side of a photo. Each one goes the way
    /// of its own corner button: to the Trash from Tendedero's folder, and
    /// only off the line from anywhere else.
    func takeDown(_ id: UUID, toTheLeft: Bool) {
        takeDown(neighbours(of: id, toTheLeft: toTheLeft))
    }

    /// One after another, and only the first makes a sound.
    private func takeDown(_ live: [Pegged]) {
        for (n, item) in live.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.06 * Double(n)) { [weak self] in
                self?.discard(item.id, quietly: n > 0)
            }
        }
    }

    /// Photos whose file was deleted or moved away fall off by themselves.
    func prune() {
        for item in items where !item.falling && !FileManager.default.fileExists(atPath: item.url.path) {
            drop(item.id, quietly: true)
        }
    }

    // MARK: Actions on one photo

    /// Copies every photo the menu was asked about, one pasteboard item each:
    /// Finder and chat windows both take a list of files, and the picture data
    /// rides along so pasting into an editor still gives a picture.
    func copy(_ id: UUID) {
        let group = targets(including: id)
        guard !group.isEmpty else { return }
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.writeObjects(group.map { item in
            let entry = NSPasteboardItem()
            // A recording is copied as the file, which apps paste as the video.
            if !item.isRecording, let png = pngData(item.url) { entry.setData(png, forType: .png) }
            entry.setString(item.url.absoluteString, forType: .fileURL)
            entry.setString("1", forType: ClipboardWatcher.ownType)
            return entry
        })

        copiedID = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            if self?.copiedID == id { self?.copiedID = nil }
        }
    }

    func open(_ id: UUID) {
        for item in targets(including: id) { imageOpener.open(item.url) }
    }

    /// Moves the file to the Trash and takes the photo off the line. When a
    /// drag ends on the Dock's Trash, macOS only reports it: deleting the file
    /// is the source app's job, as Finder does.
    @discardableResult
    func trash(_ id: UUID, quietly: Bool = false) -> Bool {
        guard let item = items.first(where: { $0.id == id }) else { return false }
        do {
            try FileManager.default.trashItem(at: item.url, resultingItemURL: nil)
            log.notice("Trashed \(item.url.lastPathComponent, privacy: .public)")
            if soundOn && !quietly { Line.trashSound?.play() }
            drop(id, quietly: true)
            return true
        } catch {
            log.error("Could not trash \(item.url.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            if !quietly { NSSound.beep() }
            return false
        }
    }

    private static let trashSound = NSSound(
        contentsOfFile: "/System/Library/Components/CoreAudio.component/Contents/SharedSupport/SystemSounds/dock/drag to trash.aif",
        byReference: true)

    /// Whether the file lives in a folder Picline saves into. Those are
    /// discarded to the Trash, or the folder would fill up with forgotten
    /// screenshots. Files anywhere else, like the Desktop, stay where they are.
    ///
    /// The default folder counts even after the user has picked another one,
    /// so pictures hung before the change are still cleaned up rather than
    /// left behind as orphans.
    func isInInbox(_ id: UUID) -> Bool {
        guard let item = items.first(where: { $0.id == id }) else { return false }
        let path = item.url.standardizedFileURL.path
        return [Inbox.folder, Inbox.defaultFolder].contains {
            path.hasPrefix($0.standardizedFileURL.path + "/")
        }
    }

    /// The corner cross and "Take down" both end up here. The cross is always
    /// one photo; the menu widens this to the group through `discardGroup`.
    func discard(_ id: UUID, quietly: Bool = false) {
        if isInInbox(id) { trash(id, quietly: quietly) } else { drop(id, quietly: quietly) }
    }

    /// The menu's "Discard" and "Take down": one after another, and only the
    /// first makes a sound.
    func discardGroup(_ id: UUID) {
        for (n, item) in targets(including: id).enumerated() {
            discard(item.id, quietly: n > 0)
        }
    }

    /// The menu's "Move to Trash", for the whole group.
    func trashGroup(_ id: UUID) {
        for (n, item) in targets(including: id).enumerated() {
            trash(item.id, quietly: n > 0)
        }
    }

    /// The oldest photo falling off a full line. Like the cross, a file from
    /// Tendedero's folder goes to the Trash, or nothing would ever take it out
    /// of that folder. If the Trash refuses it, it still leaves the line.
    /// Moves along a line that holds more than fit, from a scroll gesture.
    func scroll(by delta: CGFloat) {
        let most = CGFloat(max(0, items.count - visibleCount)) * Layout.spacing
        let next = min(most, max(0, scroll + delta))
        if next != scroll { scroll = next }
    }

    /// After Keep on line is lowered, the oldest photos past it go the way
    /// of a full line.
    func trim() {
        while liveCount > maxItems, let oldest = items.first(where: { !$0.falling }) {
            letGo(oldest.id)
        }
        scroll = 0
    }

    private func letGo(_ id: UUID) {
        if isInInbox(id), trash(id, quietly: true) { return }
        drop(id, quietly: true)
    }

    /// Inbox mode: keep the picked photos by moving them to the Desktop.
    ///
    /// A photo from the line's own folder is moved, since that folder exists
    /// only to be emptied. One that came from somewhere else is copied: the
    /// menu offers this for the line's own screenshots, and a stray foreign
    /// photo in a mixed group must not be taken out of the folder you put it
    /// in.
    func saveToDesktop(_ id: UUID, into folder: URL? = nil) {
        let group = targets(including: id)
        guard !group.isEmpty else { return }
        let desktop = folder ?? FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop")
        var trouble = false
        for item in group {
            let target = uniqueURL(in: desktop, for: item.url.lastPathComponent)
            do {
                if isInInbox(item.id) {
                    try FileManager.default.moveItem(at: item.url, to: target)
                } else {
                    try FileManager.default.copyItem(at: item.url, to: target)
                }
                drop(item.id, quietly: true)
            } catch {
                log.error("Could not save to Desktop: \(error.localizedDescription, privacy: .public)")
                trouble = true
            }
        }
        if trouble { NSSound.beep() }
    }

    private func uniqueURL(in folder: URL, for name: String) -> URL {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var candidate = folder.appendingPathComponent(name)
        var n = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = folder.appendingPathComponent("\(base) \(n)").appendingPathExtension(ext)
            n += 1
        }
        return candidate
    }

    /// Long press: open the photo in the system Markup editor. Markup does
    /// not edit video, so a recording opens in the trimming editor instead.
    func markup(_ id: UUID) {
        guard let item = items.first(where: { $0.id == id }) else { return }
        if item.isRecording {
            Trim.shared.edit(item.url, size: item.thumb.size)
        } else {
            Markup.shared.edit(item.url)
        }
    }

    /// After editing, the photo on the line shows the new version.
    func reloadThumbnail(for url: URL, thumbnail: NSImage? = nil) {
        guard let i = items.firstIndex(where: { $0.url == url && !$0.falling }),
              let thumb = thumbnail ?? makeThumbnail(url) else { return }
        items[i].thumb = thumb
    }

    /// Recover the same card through another matching file. Preserve its ID,
    /// position and tilt; deleting a duplicate never deletes either source.
    func replaceFile(at oldURL: URL, with url: URL, thumbnail: NSImage) {
        guard let index = items.firstIndex(where: { $0.url == oldURL && !$0.falling }) else { return }
        items[index].url = url
        items[index].thumb = thumbnail
        save()
    }

    func removeDuplicateOrMissingFile(_ url: URL) {
        guard let item = items.first(where: { $0.url == url && !$0.falling }) else { return }
        drop(item.id, quietly: true)
    }

    /// Quick Look on this photo, with the rest of the line a key press away.
    func quickLook(_ id: UUID) {
        let live = items.filter { !$0.falling }
        guard let index = live.firstIndex(where: { $0.id == id }) else { return }
        QuickLook.shared.show(live.map(\.url), at: index)
    }

    /// After a change of size, every photo is redrawn sharp at the new one.
    func reloadThumbnails() {
        for i in items.indices where !items[i].falling {
            if let thumb = makeThumbnail(items[i].url) { items[i].thumb = thumb }
        }
    }

    func reveal(_ id: UUID) {
        let urls = targets(including: id).map(\.url)
        guard !urls.isEmpty else { return }
        NSWorkspace.shared.activateFileViewerSelecting(urls)
    }

    /// Hands the photos to AirDrop: the system window lists the devices near
    /// you, and the one you pick gets the files. The photos stay on the line.
    ///
    /// The window belongs to the sharing service, so it is opened after the
    /// menu has closed: nothing of ours can pop a window while a menu still
    /// runs its own event loop.
    func airdrop(_ id: UUID) {
        let urls = targets(including: id).map(\.url)
            .filter { FileManager.default.fileExists(atPath: $0.path) }
        guard !urls.isEmpty,
              let service = NSSharingService(named: .sendViaAirDrop),
              service.canPerform(withItems: urls) else {
            NSSound.beep()
            return
        }
        DispatchQueue.main.async {
            // The line is a floating strip that never takes focus; the
            // AirDrop window is a normal one, so the app has to come forward
            // for it to be in front of what you were doing.
            NSApp.activate(ignoringOtherApps: true)
            service.perform(withItems: urls)
        }
    }

    // MARK: Breeze

    /// Every so often a little wind moves the line. It is the detail that
    /// makes it feel like an object and not a widget.
    private func scheduleGust() {
        DispatchQueue.main.asyncAfter(deadline: .now() + .random(in: 7...16)) { [weak self] in
            guard let self else { return }
            if !self.items.isEmpty && self.draggingID == nil { self.gust += 1 }
            self.scheduleGust()
        }
    }

    // MARK: Persistence

    private func save() {
        let paths = items.filter { !$0.falling }.map(\.url.path)
        defaults.set(paths, forKey: storeKey)
    }

    /// Everything comes back as it was. This runs before the line knows its
    /// screen, so the capacity is still the default one: hanging through
    /// `hang` would let photos fall off a wide screen's line at every launch.
    private func restore() {
        let paths = defaults.stringArray(forKey: storeKey) ?? []
        for path in paths where FileManager.default.fileExists(atPath: path) {
            let url = URL(fileURLWithPath: path)
            guard !items.contains(where: { $0.url == url }), let thumb = makeThumbnail(url) else { continue }
            items.append(Pegged(url: url, thumb: thumb))
        }
    }

    // MARK: Helpers

    private func play(_ name: String, volume: Float) {
        guard soundOn, let sound = NSSound(named: name)?.copy() as? NSSound else { return }
        sound.volume = volume
        sound.play()
    }

    private func pngData(_ url: URL) -> Data? {
        if url.pathExtension.lowercased() == "png" { return try? Data(contentsOf: url) }
        guard let tiff = NSImage(contentsOf: url)?.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff) else { return nil }
        return rep.representation(using: .png, properties: [:])
    }
}

/// Screen recordings, as macOS saves them.
func isRecording(_ url: URL) -> Bool {
    ["mov", "mp4"].contains(url.pathExtension.lowercased())
}

/// The default size covers a card at twice its size in points, as on a
/// Retina screen, and no more: every photo on the line keeps one in memory.
func makeThumbnail(_ url: URL, maxPixels: Int = Int(320 * Layout.size.scale)) -> NSImage? {
    if isRecording(url) { return firstFrame(url, maxPixels: maxPixels) }
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: maxPixels,
    ]
    guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
    return NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
}

/// A recording shows its first frame.
private func firstFrame(_ url: URL, maxPixels: Int) -> NSImage? {
    let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: maxPixels, height: maxPixels)
    guard let cg = try? generator.copyCGImage(at: .zero, actualTime: nil) else { return nil }
    return NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
}
