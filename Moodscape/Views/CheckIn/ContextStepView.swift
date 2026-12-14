import SwiftUI

struct ContextStepView: View {
    let emotion: Emotion
    @Binding var activities: Set<String>
    @Binding var people: Set<String>
    @Binding var places: Set<String>
    @Binding var note: String
    @Binding var date: Date
    let saveTitle: String
    let onSave: () -> Void

    @EnvironmentObject private var store: CheckInStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    EmotionTile(emotion: emotion, size: 64, showsName: false)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("You're feeling")
                            .font(Theme.body(.subheadline))
                            .foregroundColor(Theme.secondaryText)
                        Text(emotion.name)
                            .font(Theme.title(30))
                            .foregroundColor(.white)
                    }
                }
                .padding(.bottom, 4)

                Text("Add a little context. It's optional, but it's what makes the patterns in Insights work.")
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(TagKind.allCases) { kind in
                    TagSection(
                        kind: kind,
                        options: options(for: kind),
                        selection: binding(for: kind),
                        tint: emotion.quadrant.color
                    )
                }

                VStack(alignment: .leading, spacing: 10) {
                    Label("Anything else?", systemImage: "pencil")
                        .font(.system(.headline, design: .rounded))
                        .foregroundColor(.white)
                    ZStack(alignment: .topLeading) {
                        if note.isEmpty {
                            Text("What's going on? What might be behind this feeling?")
                                .font(Theme.body())
                                .foregroundColor(Theme.tertiaryText)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                        }
                        TextEditor(text: $note)
                            .font(Theme.body())
                            .foregroundColor(.white)
                            .frame(minHeight: 110)
                    }
                }
                .card()

                DatePicker("When", selection: $date, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.white)
                    .card()

                Button(saveTitle, action: onSave)
                    .buttonStyle(PrimaryButtonStyle(fill: emotion.quadrant.color, foreground: emotion.quadrant.textColor))
                    .padding(.top, 4)
            }
            .padding(20)
        }
    }

    private func binding(for kind: TagKind) -> Binding<Set<String>> {
        switch kind {
        case .activity: return $activities
        case .people: return $people
        case .place: return $places
        }
    }

    private func options(for kind: TagKind) -> [String] {
        var list = kind.defaults
        let selected = binding(for: kind).wrappedValue.sorted()
        for tag in store.customTags(for: kind) + selected where !list.contains(tag) {
            list.append(tag)
        }
        return list
    }
}

struct TagSection: View {
    let kind: TagKind
    let options: [String]
    @Binding var selection: Set<String>
    let tint: Color

    @State private var newTag = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(kind.prompt, systemImage: kind.icon)
                .font(.system(.headline, design: .rounded))
                .foregroundColor(.white)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Chip(title: option, selected: selection.contains(option), tint: tint) {
                        Haptics.tap()
                        if selection.contains(option) {
                            selection.remove(option)
                        } else {
                            selection.insert(option)
                        }
                    }
                }
            }

            HStack {
                Image(systemName: "plus")
                    .foregroundColor(Theme.tertiaryText)
                TextField("Add your own", text: $newTag)
                    .font(Theme.body(.subheadline))
                    .foregroundColor(.white)
                    .submitLabel(.done)
                    .onSubmit(addTag)
                if !newTag.trimmingCharacters(in: .whitespaces).isEmpty {
                    Button("Add", action: addTag)
                        .font(Theme.body(.subheadline).weight(.semibold))
                        .foregroundColor(tint)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
        }
        .card()
    }

    private func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !tag.isEmpty else { return }
        selection.insert(tag)
        newTag = ""
    }
}
