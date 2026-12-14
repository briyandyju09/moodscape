import SwiftUI

enum InsightRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    case all = "All"

    var id: String { rawValue }

    var startDate: Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        switch self {
        case .week: return calendar.date(byAdding: .day, value: -6, to: today)
        case .month: return calendar.date(byAdding: .day, value: -29, to: today)
        case .year: return calendar.date(byAdding: .day, value: -364, to: today)
        case .all: return nil
        }
    }
}

func quadrantCounts(_ items: [CheckIn]) -> [Quadrant: Int] {
    var counts: [Quadrant: Int] = [:]
    for item in items {
        if let quadrant = item.emotion?.quadrant {
            counts[quadrant, default: 0] += 1
        }
    }
    return counts
}

struct InsightsView: View {
    @EnvironmentObject private var store: CheckInStore
    @State private var range: InsightRange = .month

    private var items: [CheckIn] { store.checkIns(since: range.startDate) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Range", selection: $range) {
                        ForEach(InsightRange.allCases) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)

                    CalendarCard(checkIns: store.checkIns)

                    if items.isEmpty {
                        EmptyStateView(
                            icon: "chart.bar",
                            title: "Nothing here yet",
                            message: "Check in a few times and your patterns will start to show up here."
                        )
                        .card()
                    } else {
                        MixCard(items: items)
                        PatternsCard(items: items)
                        TimeOfDayCard(items: items)
                        TopEmotionsCard(items: items)
                        MoodMapCard(items: items)
                    }
                }
                .padding(20)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Insights")
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Mix

struct MixBar: View {
    let counts: [Quadrant: Int]
    var height: CGFloat = 14

    var body: some View {
        let total = counts.values.reduce(0, +)
        GeometryReader { geometry in
            if total == 0 {
                Capsule().fill(Color.white.opacity(0.06))
            } else {
                let present = Quadrant.allCases.filter { (counts[$0] ?? 0) > 0 }
                let available = geometry.size.width - CGFloat(max(0, present.count - 1)) * 2
                HStack(spacing: 2) {
                    ForEach(present) { quadrant in
                        Rectangle()
                            .fill(quadrant.color)
                            .frame(width: max(3, available * CGFloat(counts[quadrant] ?? 0) / CGFloat(total)))
                    }
                }
            }
        }
        .frame(height: height)
        .clipShape(Capsule())
    }
}

struct MixCard: View {
    let items: [CheckIn]

    var body: some View {
        let counts = quadrantCounts(items)
        let total = max(1, counts.values.reduce(0, +))
        let pleasant = (counts[.yellow] ?? 0) + (counts[.green] ?? 0)

        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(
                title: "Your mix",
                subtitle: "\(items.count) check-in\(items.count == 1 ? "" : "s") · \(pleasant * 100 / total)% pleasant"
            )
            MixBar(counts: counts, height: 18)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 10) {
                ForEach(Quadrant.allCases) { quadrant in
                    HStack(spacing: 8) {
                        Circle().fill(quadrant.color).frame(width: 10, height: 10)
                        Text(quadrant.shortTitle)
                            .font(Theme.body(.subheadline))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\((counts[quadrant] ?? 0) * 100 / total)%")
                            .font(Theme.body(.subheadline).monospacedDigit())
                            .foregroundColor(Theme.secondaryText)
                    }
                }
            }
        }
        .card()
    }
}

// MARK: - Calendar

struct CalendarCard: View {
    let checkIns: [CheckIn]

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let start = calendar.date(byAdding: .day, value: -28, to: weekStart) ?? weekStart
        let days: [Date] = (0..<35).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        let byDay = Dictionary(grouping: checkIns) { calendar.startOfDay(for: $0.date) }
        let symbols = Self.weekdaySymbols(calendar)

        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Last five weeks", subtitle: "Each day shows the feeling you logged most.")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                ForEach(symbols.indices, id: \.self) { index in
                    Text(symbols[index])
                        .font(Theme.body(.caption2).weight(.semibold))
                        .foregroundColor(Theme.tertiaryText)
                }
                ForEach(days, id: \.self) { day in
                    dayCell(day: day, items: byDay[day] ?? [], isToday: day == today, isFuture: day > today)
                }
            }
        }
        .card()
    }

    private func dayCell(day: Date, items: [CheckIn], isToday: Bool, isFuture: Bool) -> some View {
        let counts = quadrantCounts(items)
        let dominant = counts.max { $0.value < $1.value }?.key
        return RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(dominant?.color ?? Color.white.opacity(isFuture ? 0.02 : 0.06))
            .aspectRatio(1, contentMode: .fit)
            .overlay(
                Text("\(Calendar.current.component(.day, from: day))")
                    .font(Theme.body(.caption2).weight(.semibold))
                    .foregroundColor(dominant == nil ? Theme.tertiaryText : dominant!.textColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(Color.white, lineWidth: isToday ? 2 : 0)
            )
    }

    private static func weekdaySymbols(_ calendar: Calendar) -> [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }
}

// MARK: - Patterns

struct PatternsCard: View {
    let items: [CheckIn]

    private struct TagStat: Identifiable {
        let kind: TagKind
        let tag: String
        var total: Int
        var pleasant: Int
        var id: String { "\(kind.rawValue)|\(tag)" }
        var share: Double { Double(pleasant) / Double(max(1, total)) }
    }

    private var stats: [TagStat] {
        var map: [String: TagStat] = [:]
        for item in items {
            let pleasant = item.emotion?.quadrant.isPleasant ?? false
            for kind in TagKind.allCases {
                for tag in item.tags(for: kind) {
                    let key = "\(kind.rawValue)|\(tag)"
                    var stat = map[key] ?? TagStat(kind: kind, tag: tag, total: 0, pleasant: 0)
                    stat.total += 1
                    if pleasant { stat.pleasant += 1 }
                    map[key] = stat
                }
            }
        }
        return map.values.filter { $0.total >= 2 }
    }

    var body: some View {
        let all = stats
        let lifts = all.filter { $0.share >= 0.6 }.sorted { ($0.share, $0.total) > ($1.share, $1.total) }.prefix(3)
        let weighs = all.filter { $0.share <= 0.4 }.sorted { ($0.share, -$0.total) < ($1.share, -$1.total) }.prefix(3)

        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Patterns", subtitle: "Based on the tags you add when you check in.")
            if lifts.isEmpty && weighs.isEmpty {
                Text("Add who you're with, where you are and what you're doing when you check in. Once a tag shows up a couple of times, you'll see how it lines up with your mood.")
                    .font(Theme.body(.subheadline))
                    .foregroundColor(Theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !lifts.isEmpty {
                group(title: "Tends to lift you", icon: "arrow.up.right", color: Quadrant.green.color, stats: Array(lifts))
            }
            if !weighs.isEmpty {
                group(title: "Tends to weigh on you", icon: "arrow.down.right", color: Quadrant.blue.color, stats: Array(weighs))
            }
        }
        .card()
    }

    private func group(title: String, icon: String, color: Color, stats: [TagStat]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(Theme.body(.subheadline).weight(.semibold))
                .foregroundColor(color)
            ForEach(stats) { stat in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stat.tag)
                            .font(.system(.body, design: .rounded).weight(.semibold))
                            .foregroundColor(.white)
                        Text("\(stat.kind.label) · \(stat.total) check-ins")
                            .font(Theme.body(.caption))
                            .foregroundColor(Theme.tertiaryText)
                    }
                    Spacer()
                    Text("\(Int((stat.share * 100).rounded()))% pleasant")
                        .font(Theme.body(.subheadline).monospacedDigit())
                        .foregroundColor(Theme.secondaryText)
                }
            }
        }
    }
}

// MARK: - Time of day

struct TimeOfDayCard: View {
    let items: [CheckIn]

    private enum Part: String, CaseIterable, Identifiable {
        case morning = "Morning"
        case afternoon = "Afternoon"
        case evening = "Evening"
        case night = "Night"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .morning: return "sunrise.fill"
            case .afternoon: return "sun.max.fill"
            case .evening: return "sunset.fill"
            case .night: return "moon.stars.fill"
            }
        }

        static func of(_ date: Date) -> Part {
            switch Calendar.current.component(.hour, from: date) {
            case 5..<12: return .morning
            case 12..<17: return .afternoon
            case 17..<22: return .evening
            default: return .night
            }
        }
    }

    var body: some View {
        let grouped = Dictionary(grouping: items) { Part.of($0.date) }
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Time of day")
            ForEach(Part.allCases) { part in
                let partItems = grouped[part] ?? []
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(part.rawValue, systemImage: part.icon)
                            .font(Theme.body(.subheadline).weight(.semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(partItems.count)")
                            .font(Theme.body(.caption).monospacedDigit())
                            .foregroundColor(Theme.tertiaryText)
                    }
                    MixBar(counts: quadrantCounts(partItems), height: 10)
                }
            }
        }
        .card()
    }
}

// MARK: - Top emotions

struct TopEmotionsCard: View {
    let items: [CheckIn]

    var body: some View {
        let counts = Dictionary(grouping: items, by: { $0.emotionName }).mapValues { $0.count }
        let top = counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }.prefix(5)
        let maxCount = top.first?.value ?? 1

        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Most frequent feelings")
            ForEach(Array(top), id: \.key) { entry in
                let emotion = EmotionCatalog.emotion(named: entry.key)
                HStack(spacing: 10) {
                    Text(entry.key)
                        .font(Theme.body(.subheadline).weight(.semibold))
                        .foregroundColor(.white)
                        .frame(width: 104, alignment: .leading)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    GeometryReader { geometry in
                        Capsule()
                            .fill(emotion?.color ?? Color.gray)
                            .frame(width: max(8, geometry.size.width * CGFloat(entry.value) / CGFloat(maxCount)))
                    }
                    .frame(height: 12)
                    Text("\(entry.value)")
                        .font(Theme.body(.subheadline).monospacedDigit())
                        .foregroundColor(Theme.secondaryText)
                        .frame(width: 30, alignment: .trailing)
                }
            }
        }
        .card()
    }
}

// MARK: - Mood map

struct MoodMapCard: View {
    let items: [CheckIn]

    var body: some View {
        let counts = Dictionary(grouping: items, by: { $0.emotionName }).mapValues { $0.count }
        let maxCount = max(1, counts.values.max() ?? 1)

        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Where you've been", subtitle: "Brighter squares are feelings you log more often.")
            HStack(alignment: .center, spacing: 6) {
                Text("Energy")
                    .font(Theme.body(.caption2).weight(.semibold))
                    .foregroundColor(Theme.tertiaryText)
                    .rotationEffect(.degrees(-90))
                    .fixedSize()
                    .frame(width: 14)
                VStack(spacing: 6) {
                    VStack(spacing: 3) {
                        ForEach(0..<10, id: \.self) { row in
                            HStack(spacing: 3) {
                                ForEach(0..<10, id: \.self) { col in
                                    cell(EmotionCatalog.emotion(row: row, col: col), counts: counts, maxCount: maxCount)
                                }
                            }
                        }
                    }
                    Text("Pleasantness →")
                        .font(Theme.body(.caption2).weight(.semibold))
                        .foregroundColor(Theme.tertiaryText)
                }
            }
        }
        .card()
    }

    private func cell(_ emotion: Emotion, counts: [String: Int], maxCount: Int) -> some View {
        let count = counts[emotion.name] ?? 0
        let fill: Color = count == 0
            ? Color.white.opacity(0.05)
            : emotion.color.opacity(0.3 + 0.7 * Double(count) / Double(maxCount))
        return RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(fill)
            .aspectRatio(1, contentMode: .fit)
    }
}
