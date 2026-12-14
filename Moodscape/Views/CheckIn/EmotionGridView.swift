import SwiftUI

/// The full 10 × 10 grid, opened at the chosen quadrant. Drag to explore, tap to pick.
struct EmotionGridView: View {
    let initialQuadrant: Quadrant
    @Binding var selection: Emotion?
    var onNext: () -> Void

    private let tileSize: CGFloat = 92
    private let spacing: CGFloat = 12

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView([.horizontal, .vertical], showsIndicators: false) {
                    VStack(spacing: spacing) {
                        ForEach(0..<10, id: \.self) { row in
                            HStack(spacing: spacing) {
                                ForEach(0..<10, id: \.self) { col in
                                    tile(EmotionCatalog.emotion(row: row, col: col))
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 70)
                    .padding(.bottom, 40)
                }
                .onAppear {
                    let target = selection ?? initialQuadrant.centerEmotion
                    DispatchQueue.main.async {
                        proxy.scrollTo(target.id, anchor: .center)
                    }
                }
                .overlay(alignment: .top) {
                    jumpBar(proxy)
                }
            }

            bottomPanel
        }
    }

    private func tile(_ emotion: Emotion) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selection = emotion
            }
        } label: {
            EmotionTile(
                emotion: emotion,
                size: tileSize,
                selected: selection == emotion,
                dimmed: selection != nil && selection != emotion
            )
        }
        .buttonStyle(.plain)
        .id(emotion.id)
        .accessibilityLabel("\(emotion.name). \(emotion.definition)")
    }

    private func jumpBar(_ proxy: ScrollViewProxy) -> some View {
        HStack(spacing: 10) {
            ForEach(Quadrant.allCases) { quadrant in
                Button {
                    withAnimation(.easeInOut(duration: 0.45)) {
                        proxy.scrollTo(quadrant.centerEmotion.id, anchor: .center)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Circle().fill(quadrant.color).frame(width: 10, height: 10)
                        Text(quadrant.shortTitle)
                            .font(Theme.body(.caption).weight(.semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.black.opacity(0.55)))
                }
            }
        }
        .padding(.top, 10)
    }

    private var bottomPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let emotion = selection {
                HStack(spacing: 8) {
                    Circle().fill(emotion.quadrant.color).frame(width: 10, height: 10)
                    Text(emotion.quadrant.title)
                        .font(Theme.body(.caption).weight(.semibold))
                        .foregroundColor(Theme.secondaryText)
                }
                Text(emotion.name)
                    .font(Theme.title(32))
                    .foregroundColor(.white)
                Text(emotion.definition)
                    .font(Theme.body())
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button("Next", action: onNext)
                    .buttonStyle(PrimaryButtonStyle())
            } else {
                Text("Which word fits best?")
                    .font(Theme.title(24))
                    .foregroundColor(.white)
                Text("Tap a feeling to see what it means. Drag to explore the feelings around it.")
                    .font(Theme.body())
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 220, maxHeight: 220, alignment: .topLeading)
        .background(
            Theme.background
                .shadow(color: .black.opacity(0.6), radius: 20, y: -8)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
