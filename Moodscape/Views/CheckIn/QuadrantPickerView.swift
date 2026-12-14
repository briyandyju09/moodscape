import SwiftUI

struct QuadrantPickerView: View {
    var onPick: (Quadrant) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("How are you feeling right now?")
                    .font(Theme.title(30))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Start with a color. How much energy do you have, and how pleasant do you feel?")
                    .font(Theme.body())
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            HStack(alignment: .center, spacing: 8) {
                VStack {
                    axisLabel("More\nenergy")
                    Spacer()
                    axisLabel("Less\nenergy")
                }
                .frame(width: 44)

                VStack(spacing: 10) {
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            tile(.red)
                            tile(.yellow)
                        }
                        HStack(spacing: 10) {
                            tile(.blue)
                            tile(.green)
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)

                    HStack {
                        axisLabel("Unpleasant")
                        Spacer()
                        axisLabel("Pleasant")
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(20)
    }

    private func axisLabel(_ text: String) -> some View {
        Text(text)
            .font(Theme.body(.caption).weight(.semibold))
            .foregroundColor(Theme.tertiaryText)
            .multilineTextAlignment(.center)
    }

    private func tile(_ quadrant: Quadrant) -> some View {
        Button {
            onPick(quadrant)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                Text(quadrant.shortTitle)
                    .font(Theme.title(24))
                Text(quadrant.examples)
                    .font(Theme.body(.footnote))
                    .opacity(0.75)
                    .lineLimit(2)
            }
            .foregroundColor(quadrant.textColor)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [quadrant.color, quadrant.color(intensity: 0.35)],
                            startPoint: quadrant.outerCorner,
                            endPoint: .center
                        )
                    )
            )
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("\(quadrant.shortTitle): \(quadrant.title). For example \(quadrant.examples)")
    }
}
