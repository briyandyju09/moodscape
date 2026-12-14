import SwiftUI

/// The full check-in: quadrant → specific word → context → suggestions.
/// Pass an existing check-in to edit it instead.
struct CheckInFlow: View {
    enum Step: Int {
        case quadrant, emotion, context, done
    }

    @EnvironmentObject private var store: CheckInStore
    @Environment(\.dismiss) private var dismiss

    private let existing: CheckIn?

    @State private var step: Step
    @State private var quadrant: Quadrant
    @State private var emotion: Emotion?
    @State private var activities: Set<String>
    @State private var people: Set<String>
    @State private var places: Set<String>
    @State private var note: String
    @State private var date: Date
    @State private var saved: CheckIn?

    init(existing: CheckIn? = nil) {
        self.existing = existing
        let emotion = existing.flatMap { EmotionCatalog.emotion(named: $0.emotionName) }
        _step = State(initialValue: existing == nil ? .quadrant : .emotion)
        _quadrant = State(initialValue: emotion?.quadrant ?? .yellow)
        _emotion = State(initialValue: emotion)
        _activities = State(initialValue: Set(existing?.activities ?? []))
        _people = State(initialValue: Set(existing?.people ?? []))
        _places = State(initialValue: Set(existing?.places ?? []))
        _note = State(initialValue: existing?.note ?? "")
        _date = State(initialValue: existing?.date ?? Date())
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    switch step {
                    case .quadrant:
                        QuadrantPickerView { picked in
                            quadrant = picked
                            emotion = nil
                            go(to: .emotion)
                        }
                    case .emotion:
                        EmotionGridView(initialQuadrant: quadrant, selection: $emotion) {
                            go(to: .context)
                        }
                    case .context:
                        if let emotion = emotion {
                            ContextStepView(
                                emotion: emotion,
                                activities: $activities,
                                people: $people,
                                places: $places,
                                note: $note,
                                date: $date,
                                saveTitle: existing == nil ? "Save check-in" : "Save changes",
                                onSave: save
                            )
                        }
                    case .done:
                        if let saved = saved {
                            DoneStepView(checkIn: saved) { dismiss() }
                        }
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            if step == .emotion || step == .context {
                Button {
                    go(to: step == .context ? .emotion : .quadrant)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
            } else {
                Color.clear.frame(width: 40, height: 40)
            }

            Spacer()

            if step != .done {
                PageDots(count: 3, current: step.rawValue)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func go(to next: Step) {
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.88)) {
            step = next
        }
    }

    private func save() {
        guard let emotion = emotion else { return }
        let checkIn = CheckIn(
            id: existing?.id ?? UUID(),
            date: date,
            emotionName: emotion.name,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            activities: activities.sorted(),
            people: people.sorted(),
            places: places.sorted()
        )
        store.save(checkIn)
        Haptics.success()
        if existing != nil {
            dismiss()
        } else {
            saved = checkIn
            go(to: .done)
        }
    }
}
