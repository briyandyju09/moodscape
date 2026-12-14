import SwiftUI

struct RGB: Hashable {
    var r: Double
    var g: Double
    var b: Double

    func mixed(with other: RGB, amount t: Double) -> RGB {
        RGB(r: r + (other.r - r) * t,
            g: g + (other.g - g) * t,
            b: b + (other.b - b) * t)
    }

    var color: Color { Color(red: r, green: g, blue: b) }
}

/// The four regions of the energy × pleasantness grid.
enum Quadrant: String, Codable, CaseIterable, Identifiable {
    case red, yellow, blue, green

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .red: return "Charged"
        case .yellow: return "Bright"
        case .blue: return "Heavy"
        case .green: return "Settled"
        }
    }

    var title: String {
        switch self {
        case .red: return "High energy, unpleasant"
        case .yellow: return "High energy, pleasant"
        case .blue: return "Low energy, unpleasant"
        case .green: return "Low energy, pleasant"
        }
    }

    var examples: String {
        switch self {
        case .red: return "Stressed, angry, anxious"
        case .yellow: return "Excited, happy, proud"
        case .blue: return "Sad, tired, lonely"
        case .green: return "Calm, content, grateful"
        }
    }

    var isPleasant: Bool { self == .yellow || self == .green }

    var affirmation: String {
        switch self {
        case .red:
            return "That's a lot of energy pushing against you. Naming it is a real first step."
        case .yellow:
            return "Nice. Noticing good moments makes it easier to find your way back to them."
        case .blue:
            return "Thanks for being honest with yourself. Heavy feelings are easier to carry once they have a name."
        case .green:
            return "Good to hear. Quiet, settled moments are worth noticing too."
        }
    }

    var rgb: RGB {
        switch self {
        case .red: return RGB(r: 0.98, g: 0.36, b: 0.30)
        case .yellow: return RGB(r: 0.99, g: 0.77, b: 0.24)
        case .blue: return RGB(r: 0.33, g: 0.53, b: 0.96)
        case .green: return RGB(r: 0.33, g: 0.79, b: 0.54)
        }
    }

    var color: Color { rgb.color }

    /// Tiles near the middle of the grid are softer; tiles at the edges are vivid.
    func color(intensity: Double) -> Color {
        let muted = rgb.mixed(with: RGB(r: 0.40, g: 0.40, b: 0.44), amount: 0.45)
        return muted.mixed(with: rgb, amount: min(1, max(0, intensity))).color
    }

    var textColor: Color { self == .blue ? .white : Color.black.opacity(0.85) }

    /// The corner of the grid this quadrant occupies.
    var outerCorner: UnitPoint {
        switch self {
        case .red: return .topLeading
        case .yellow: return .topTrailing
        case .blue: return .bottomLeading
        case .green: return .bottomTrailing
        }
    }

    var centerCell: (row: Int, col: Int) {
        switch self {
        case .red: return (2, 2)
        case .yellow: return (2, 7)
        case .blue: return (7, 2)
        case .green: return (7, 7)
        }
    }

    var centerEmotion: Emotion {
        EmotionCatalog.emotion(row: centerCell.row, col: centerCell.col)
    }
}
