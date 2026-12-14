import SwiftUI
import UIKit

enum Theme {
    static let background = Color(red: 0.055, green: 0.055, blue: 0.07)
    static let card = Color.white.opacity(0.06)
    static let cardStroke = Color.white.opacity(0.08)
    static let secondaryText = Color.white.opacity(0.62)
    static let tertiaryText = Color.white.opacity(0.4)

    static func title(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func body(_ style: Font.TextStyle = .body) -> Font {
        .system(style, design: .rounded)
    }
}

enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

struct CardModifier: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.cardStroke, lineWidth: 1)
            )
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var fill: Color = .white
    var foreground: Color = .black

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded))
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(Capsule().fill(fill))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct Chip: View {
    let title: String
    let selected: Bool
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .foregroundColor(selected ? .black : .white)
                .background(Capsule().fill(selected ? tint : Color.white.opacity(0.08)))
        }
        .buttonStyle(PressableStyle())
    }
}

struct EmotionTile: View {
    let emotion: Emotion
    var size: CGFloat = 92
    var selected = false
    var dimmed = false
    var showsName = true

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
        shape
            .fill(
                LinearGradient(
                    colors: [emotion.color, emotion.color.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Group {
                    if showsName {
                        Text(emotion.name)
                            .font(.system(size: size * 0.165, weight: .bold, design: .rounded))
                            .foregroundColor(emotion.quadrant.textColor)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.6)
                            .padding(size * 0.08)
                    }
                }
            )
            .overlay(shape.stroke(Color.white, lineWidth: selected ? 3 : 0))
            .frame(width: size, height: size)
            .scaleEffect(selected ? 1.1 : 1)
            .opacity(dimmed ? 0.35 : 1)
    }
}

struct StrategyRow: View {
    let strategy: Strategy

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: strategy.category.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
                .frame(width: 42, height: 42)
                .background(Circle().fill(strategy.category.tint))
            VStack(alignment: .leading, spacing: 4) {
                Text(strategy.title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.white)
                Text("\(strategy.minutes) min · \(strategy.category.rawValue)")
                    .font(Theme.body(.caption))
                    .foregroundColor(Theme.tertiaryText)
                Text(strategy.summary)
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.secondaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.tertiaryText)
                .padding(.top, 4)
        }
        .card()
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Theme.title(20))
                .foregroundColor(.white)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .semibold))
                .foregroundColor(Theme.tertiaryText)
            Text(title)
                .font(Theme.title(22))
                .foregroundColor(.white)
            Text(message)
                .font(Theme.body())
                .foregroundColor(Theme.secondaryText)
                .multilineTextAlignment(.center)
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 8)
                    .padding(.horizontal, 30)
            }
        }
        .padding(30)
        .frame(maxWidth: .infinity)
    }
}

/// A rounded rectangle that blends the four quadrant colors from their corners.
struct MoodGradient: View {
    var cornerRadius: CGFloat = 28

    var body: some View {
        ZStack {
            Quadrant.green.color
            ForEach([Quadrant.red, .yellow, .blue], id: \.self) { quadrant in
                RadialGradient(
                    colors: [quadrant.color, quadrant.color.opacity(0)],
                    center: quadrant.outerCorner,
                    startRadius: 0,
                    endRadius: 260
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

struct ExportFile: Identifiable {
    let id = UUID()
    let url: URL
}

struct CrisisNote: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "heart.fill")
                .foregroundColor(Quadrant.red.color)
            Text("If you're thinking about harming yourself, please reach out now. Contact your local emergency number or a crisis line. In the US, call or text 988.")
                .font(Theme.body(.footnote))
                .foregroundColor(Theme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }
}

extension Date {
    var dayTitle: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) { return "Today" }
        if calendar.isDateInYesterday(self) { return "Yesterday" }
        return formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    var timeText: String { formatted(date: .omitted, time: .shortened) }
}
