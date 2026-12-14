import SwiftUI
import UIKit

struct ToolsView: View {
    @State private var filter: Quadrant?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Short exercises for whatever you're feeling. Pick one that fits right now.")
                        .font(Theme.body())
                        .foregroundColor(Theme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    filterBar

                    ForEach(Strategy.Category.allCases) { category in
                        let list = strategies(in: category)
                        if !list.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(category.rawValue, systemImage: category.icon)
                                    .font(Theme.title(20))
                                    .foregroundColor(category.tint)
                                ForEach(list) { strategy in
                                    NavigationLink(destination: StrategyDetailView(strategy: strategy)) {
                                        StrategyRow(strategy: strategy)
                                    }
                                    .buttonStyle(PressableStyle())
                                }
                            }
                        }
                    }

                    CrisisNote()
                }
                .padding(20)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Tools")
        }
        .navigationViewStyle(.stack)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", color: .white, selected: filter == nil) { filter = nil }
                ForEach(Quadrant.allCases) { quadrant in
                    filterChip(title: quadrant.shortTitle, color: quadrant.color, selected: filter == quadrant) {
                        filter = quadrant
                    }
                }
            }
        }
    }

    private func filterChip(title: String, color: Color, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.2)) { action() }
        } label: {
            HStack(spacing: 6) {
                if title != "All" {
                    Circle().fill(selected ? Color.black.opacity(0.7) : color).frame(width: 9, height: 9)
                }
                Text(title)
                    .font(Theme.body(.subheadline).weight(.semibold))
            }
            .foregroundColor(selected ? .black : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Capsule().fill(selected ? color : Color.white.opacity(0.08)))
        }
        .buttonStyle(PressableStyle())
    }

    private func strategies(in category: Strategy.Category) -> [Strategy] {
        StrategyCatalog.all.filter { strategy in
            strategy.category == category && (filter.map { strategy.quadrants.contains($0) } ?? true)
        }
    }
}

struct StrategyDetailView: View {
    let strategy: Strategy
    @State private var breathing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 10) {
                    Image(systemName: strategy.category.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(strategy.category.tint))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(strategy.category.rawValue.uppercased())
                            .font(Theme.body(.caption).weight(.bold))
                            .foregroundColor(strategy.category.tint)
                        Text("About \(strategy.minutes) min")
                            .font(Theme.body(.subheadline))
                            .foregroundColor(Theme.secondaryText)
                    }
                }

                Text(strategy.title)
                    .font(Theme.title(34))
                    .foregroundColor(.white)

                Text(strategy.summary)
                    .font(Theme.body(.title3))
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Good for")
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.tertiaryText)
                HStack(spacing: 8) {
                    ForEach(strategy.quadrants) { quadrant in
                        HStack(spacing: 5) {
                            Circle().fill(quadrant.color).frame(width: 9, height: 9)
                            Text(quadrant.shortTitle)
                                .font(Theme.body(.subheadline).weight(.semibold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.08)))
                    }
                }

                if strategy.breathing != nil {
                    Button {
                        breathing = true
                    } label: {
                        Label("Start guided breathing", systemImage: "play.fill")
                    }
                    .buttonStyle(PrimaryButtonStyle(fill: strategy.category.tint))
                }

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(strategy.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 14) {
                            Text("\(index + 1)")
                                .font(Theme.body(.subheadline).weight(.bold))
                                .foregroundColor(.black)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Color.white.opacity(0.85)))
                            Text(step)
                                .font(Theme.body())
                                .foregroundColor(.white)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 3)
                        }
                    }
                }
                .card()
            }
            .padding(20)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $breathing) {
            if let pattern = strategy.breathing {
                BreathingView(title: strategy.title, pattern: pattern, tint: strategy.category.tint)
            }
        }
    }
}

struct BreathingView: View {
    let title: String
    let pattern: BreathingPattern
    let tint: Color

    @Environment(\.dismiss) private var dismiss
    @State private var startDate: Date?

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Text(title)
                        .font(Theme.title(20))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.white.opacity(0.08)))
                    }
                }

                Spacer()

                if let startDate = startDate {
                    TimelineView(.animation) { context in
                        let state = pattern.state(at: context.date.timeIntervalSince(startDate))
                        circle(
                            scale: state.scale,
                            label: state.label,
                            detail: state.finished ? "\(pattern.rounds) rounds done" : "\(state.secondsLeftInPhase)  ·  round \(state.round) of \(pattern.rounds)"
                        )
                    }
                } else {
                    circle(scale: pattern.phases.last?.scale ?? 0.45, label: "Get comfortable", detail: "\(pattern.rounds) rounds")
                }

                Spacer()

                Button(startDate == nil ? "Begin" : "Restart") {
                    Haptics.tap()
                    startDate = Date()
                }
                .buttonStyle(PrimaryButtonStyle(fill: tint))
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func circle(scale: Double, label: String, detail: String) -> some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.25), lineWidth: 2)
                .frame(width: 280, height: 280)
            Circle()
                .fill(RadialGradient(colors: [tint, tint.opacity(0.35)], center: .center, startRadius: 10, endRadius: 150))
                .frame(width: 280, height: 280)
                .scaleEffect(scale)
            VStack(spacing: 6) {
                Text(label)
                    .font(Theme.title(28))
                    .foregroundColor(.white)
                Text(detail)
                    .font(Theme.body(.subheadline).monospacedDigit())
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .frame(height: 300)
    }
}
