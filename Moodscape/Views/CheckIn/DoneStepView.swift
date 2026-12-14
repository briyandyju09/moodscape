import SwiftUI

struct DoneStepView: View {
    let checkIn: CheckIn
    var onDone: () -> Void

    @State private var openStrategy: Strategy?

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let emotion = checkIn.emotion {
                    EmotionTile(emotion: emotion, size: 130)
                        .padding(.top, 24)

                    VStack(spacing: 8) {
                        Text("Noted: \(emotion.name.lowercased())")
                            .font(Theme.title(28))
                            .foregroundColor(.white)
                        Text(emotion.quadrant.affirmation)
                            .font(Theme.body())
                            .foregroundColor(Theme.secondaryText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 10)

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Something that might help")
                        ForEach(StrategyCatalog.suggestions(for: emotion.quadrant)) { strategy in
                            Button {
                                openStrategy = strategy
                            } label: {
                                StrategyRow(strategy: strategy)
                            }
                            .buttonStyle(PressableStyle())
                        }
                    }
                    .padding(.top, 8)

                    if emotion.quadrant == .blue && emotion.intensity >= 0.75 {
                        CrisisNote()
                    }
                }

                Button("Done", action: onDone)
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .sheet(item: $openStrategy) { strategy in
            NavigationView {
                StrategyDetailView(strategy: strategy)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { openStrategy = nil }
                        }
                    }
            }
            .preferredColorScheme(.dark)
        }
    }
}
