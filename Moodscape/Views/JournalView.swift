import SwiftUI

struct JournalView: View {
    @EnvironmentObject private var store: CheckInStore
    @State private var checkingIn = false

    private struct DaySection: Identifiable {
        let day: Date
        let items: [CheckIn]
        var id: Date { day }
    }

    private var sections: [DaySection] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.checkIns) { calendar.startOfDay(for: $0.date) }
        return grouped
            .map { DaySection(day: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        NavigationView {
            Group {
                if store.checkIns.isEmpty {
                    ScrollView {
                        EmptyStateView(
                            icon: "book.closed",
                            title: "Your journal is empty",
                            message: "Every check-in you make shows up here, with what you were doing and who you were with.",
                            actionTitle: "Check in now",
                            action: { checkingIn = true }
                        )
                        .padding(.top, 60)
                    }
                } else {
                    List {
                        ForEach(sections) { section in
                            Section(header: Text(section.day.dayTitle).font(Theme.body(.subheadline).weight(.semibold))) {
                                ForEach(section.items) { checkIn in
                                    NavigationLink(destination: CheckInDetailView(checkInID: checkIn.id)) {
                                        CheckInRow(checkIn: checkIn)
                                    }
                                    .listRowBackground(Theme.card)
                                }
                                .onDelete { offsets in
                                    offsets.map { section.items[$0] }.forEach { store.delete($0) }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        checkingIn = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New check-in")
                }
            }
        }
        .navigationViewStyle(.stack)
        .fullScreenCover(isPresented: $checkingIn) {
            CheckInFlow().environmentObject(store)
        }
    }
}

struct CheckInRow: View {
    let checkIn: CheckIn

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(checkIn.emotion?.color ?? Color.gray)
                .frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 3) {
                Text(checkIn.emotionName)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(Theme.body(.caption))
                    .foregroundColor(Theme.secondaryText)
                    .lineLimit(1)
                if !checkIn.note.isEmpty {
                    Text(checkIn.note)
                        .font(Theme.body(.caption))
                        .foregroundColor(Theme.tertiaryText)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var subtitle: String {
        ([checkIn.date.timeText] + checkIn.allTags).joined(separator: " · ")
    }
}

struct CheckInDetailView: View {
    let checkInID: UUID

    @EnvironmentObject private var store: CheckInStore
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingDelete = false

    var body: some View {
        Group {
            if let checkIn = store.checkIn(id: checkInID) {
                content(checkIn)
            } else {
                EmptyStateView(icon: "trash", title: "Deleted", message: "This check-in no longer exists.")
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ checkIn: CheckIn) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let emotion = checkIn.emotion {
                    HStack(spacing: 16) {
                        EmotionTile(emotion: emotion, size: 84, showsName: false)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(emotion.name)
                                .font(Theme.title(32))
                                .foregroundColor(.white)
                            Text(emotion.quadrant.title)
                                .font(Theme.body(.subheadline))
                                .foregroundColor(Theme.secondaryText)
                        }
                    }
                    Text(emotion.definition)
                        .font(Theme.body())
                        .foregroundColor(Theme.secondaryText)
                }

                Label(checkIn.date.formatted(date: .complete, time: .shortened), systemImage: "clock")
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.secondaryText)

                ForEach(TagKind.allCases) { kind in
                    let tags = checkIn.tags(for: kind)
                    if !tags.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(kind.prompt, systemImage: kind.icon)
                                .font(.system(.headline, design: .rounded))
                                .foregroundColor(.white)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], alignment: .leading, spacing: 8) {
                                ForEach(tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(Theme.body(.subheadline).weight(.semibold))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity)
                                        .foregroundColor(.white)
                                        .background(Capsule().fill(Color.white.opacity(0.1)))
                                }
                            }
                        }
                        .card()
                    }
                }

                if !checkIn.note.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Note", systemImage: "pencil")
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                        Text(checkIn.note)
                            .font(Theme.body())
                            .foregroundColor(Theme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .card()
                }
            }
            .padding(20)
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    editing = true
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Edit")
                Button {
                    confirmingDelete = true
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Delete")
            }
        }
        .fullScreenCover(isPresented: $editing) {
            CheckInFlow(existing: checkIn).environmentObject(store)
        }
        .confirmationDialog("Delete this check-in?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                store.delete(checkIn)
                dismiss()
            }
        }
    }
}
