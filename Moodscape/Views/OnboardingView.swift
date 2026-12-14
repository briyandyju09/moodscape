import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var page = 0

    private let pages: [(title: String, message: String)] = [
        ("Name what\nyou feel",
         "Pick the word that fits your mood in a few taps. The more precise the word, the easier the feeling is to work with."),
        ("Spot your\npatterns",
         "See how people, places, activities and time of day line up with how you feel."),
        ("Find what\nhelps",
         "Short, practical exercises for whatever you're feeling. Everything stays on your phone.")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()

            DriftingEmotionField()
                .ignoresSafeArea()

            LinearGradient(
                stops: [
                    .init(color: Theme.background.opacity(0), location: 0.2),
                    .init(color: Theme.background.opacity(0.85), location: 0.55),
                    .init(color: Theme.background, location: 0.75)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        VStack(spacing: 14) {
                            Text(pages[index].title)
                                .font(Theme.title(40))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            Text(pages[index].message)
                                .font(Theme.body())
                                .foregroundColor(Theme.secondaryText)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, 30)
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 230)

                PageDots(count: pages.count, current: page)

                Button(page < pages.count - 1 ? "Continue" : "Get started") {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        finish()
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 24)

                Text("No account. No ads. Your check-ins never leave this device.")
                    .font(Theme.body(.footnote))
                    .foregroundColor(Theme.tertiaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            .padding(.bottom, 20)
        }
    }

    private func finish() {
        // Turns on an evening reminder; iOS asks for notification permission first.
        ReminderManager.shared.setOn(true, for: .evening)
        withAnimation { hasOnboarded = true }
    }
}

struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Color.white : Color.white.opacity(0.25))
                    .frame(width: index == current ? 22 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: current)
    }
}

/// The whole emotion grid drifting slowly behind the onboarding text.
struct DriftingEmotionField: View {
    @State private var drift = false

    var body: some View {
        Color.clear
            .overlay(
                EmotionField(tileSize: 104, spacing: 12)
                    .fixedSize()
                    .offset(x: drift ? 70 : -70, y: drift ? -60 : -200)
            )
            .clipped()
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeInOut(duration: 16).repeatForever(autoreverses: true)) {
                    drift = true
                }
            }
    }
}

struct EmotionField: View {
    let tileSize: CGFloat
    let spacing: CGFloat

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(0..<10, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<10, id: \.self) { col in
                        EmotionTile(emotion: EmotionCatalog.emotion(row: row, col: col), size: tileSize)
                    }
                }
            }
        }
    }
}
