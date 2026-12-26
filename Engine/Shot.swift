import Foundation

extension String {
    /// "push in" becomes "Push in", for labels and menus.
    var sentence: String { self.prefix(1).uppercased() + self.dropFirst() }
}

enum Framing: Int, Codable, CaseIterable, Identifiable {
    case extremeWide, wide, fullBody, medium, closeUp, extremeCloseUp
    var id: Int { rawValue }
    var label: String { ["extreme wide", "wide", "full body", "medium", "close-up", "extreme close-up"][rawValue] }
    /// Camera distance and aim height, in meters.
    var distance: Double { [12, 7, 4, 2, 1, 0.55][rawValue] }
    var aim: Double { [1, 1, 0.95, 1.25, 1.55, 1.62][rawValue] }
    static func clamped(_ value: Int) -> Framing { Framing(rawValue: min(5, max(0, value)))! }
}

enum CameraMove: String, Codable, CaseIterable, Identifiable {
    case still = "static", pushIn = "push in", pullOut = "pull out", zoomIn = "zoom in", zoomOut = "zoom out"
    case panLeft = "pan left", panRight = "pan right", tiltUp = "tilt up", tiltDown = "tilt down"
    case slideLeft = "slide left", slideRight = "slide right", orbitLeft = "orbit left", orbitRight = "orbit right"
    case follow, rise, lower
    var id: String { rawValue }
    var isZoom: Bool { self == .zoomIn || self == .zoomOut }
    var goesIn: Bool { self == .pushIn || self == .zoomIn }
    var goesOut: Bool { self == .pullOut || self == .zoomOut }
    var changesSize: Bool { goesIn || goesOut }
    var isPan: Bool { self == .panLeft || self == .panRight }
    var isTilt: Bool { self == .tiltUp || self == .tiltDown }
    var isSlide: Bool { self == .slideLeft || self == .slideRight }
    var isOrbit: Bool { self == .orbitLeft || self == .orbitRight }
    var isLeft: Bool { self == .panLeft || self == .slideLeft || self == .orbitLeft }
    /// The same move to the other side, or the move itself if it has no sides.
    var mirrored: CameraMove {
        switch self {
        case .panLeft: return .panRight
        case .panRight: return .panLeft
        case .slideLeft: return .slideRight
        case .slideRight: return .slideLeft
        case .orbitLeft: return .orbitRight
        case .orbitRight: return .orbitLeft
        default: return self
        }
    }
}

enum CameraAngle: String, Codable, CaseIterable, Identifiable {
    case eyeLevel = "eye level", low, high, overhead
    var id: String { rawValue }
    /// From lowest to highest, for "lower" and "higher" corrections.
    static let ladder: [CameraAngle] = [.low, .eyeLevel, .high, .overhead]
}

enum ViewSide: String, Codable, CaseIterable, Identifiable {
    case front, behind, left = "left side", right = "right side", overShoulder = "over the shoulder"
    var id: String { rawValue }
}

enum PersonAction: String, Codable, CaseIterable, Identifiable {
    case stands
    case walksIn = "walks in", walksForward = "walks forward", walksToward = "walks toward camera", walksAway = "walks away"
    case runsIn = "runs in", runsForward = "runs forward", runsToward = "runs toward camera", runsAway = "runs away"
    case turnsAround = "turns around", sits, waves, jumps
    var id: String { rawValue }
    var isRun: Bool { rawValue.hasPrefix("runs") }
    var travels: Bool { isRun || rawValue.hasPrefix("walks") }
    var entersFrame: Bool { self == .walksIn || self == .runsIn }
    var goesToward: Bool { self == .walksToward || self == .runsToward }
    var goesAway: Bool { self == .walksAway || self == .runsAway }
}

enum CameraFeel: String, Codable, CaseIterable, Identifiable {
    case smooth, handheld
    var id: String { rawValue }
}

struct Shot: Codable, Identifiable, Equatable {
    var id = UUID()
    var text = ""
    var from: Framing = .fullBody
    var to: Framing = .fullBody
    var move: CameraMove = .still
    var seconds: Double = 4
    var angle: CameraAngle = .eyeLevel
    var side: ViewSide = .front
    var action: PersonAction = .stands
    var feel: CameraFeel = .smooth
    var people = 1
    /// Choices the editor never stated.
    var guesses: [String] = []
    /// Camera moves that were mentioned but not drawn.
    var leftOut: [CameraMove] = []
    /// Something in the description the drawing can't show.
    var cannotDraw: String?
    /// What Apple Intelligence decided, with the words it went by.
    var readByAI: [String] = []
    /// True once the shot no longer matches the original words.
    var edited = false

    /// One line that tells Apple Intelligence what a change is about.
    var summary: String {
        let framing = move.changesSize ? "\(from.label) to \(to.label)" : from.label
        return [framing, move.rawValue, angle.rawValue, side.rawValue, "person " + action.rawValue].joined(separator: ", ")
    }

    /// Keeps the settings consistent with each other after any change.
    mutating func tidy() {
        if !move.changesSize {
            from = to
        } else if move.goesIn, from.rawValue >= to.rawValue {
            to = .clamped(max(1, to.rawValue)); from = .clamped(to.rawValue - 2)
        } else if move.goesOut, from.rawValue <= to.rawValue {
            to = .clamped(min(4, to.rawValue)); from = .clamped(to.rawValue + 2)
        }
        if move == .follow, !action.travels { action = .walksForward }
        if side == .overShoulder { people = 2 }
    }
}

enum FrameShape: String, Codable, CaseIterable, Identifiable {
    case horizontal = "Horizontal 16:9", vertical = "Vertical 9:16"
    var id: String { rawValue }
    var ratio: Double { self == .horizontal ? 16.0 / 9 : 9.0 / 16 }
}

struct Project: Codable, Identifiable, Equatable {
    var id = UUID()
    var name = "New project"
    var shape: FrameShape = .horizontal
    var shots: [Shot] = []
}
