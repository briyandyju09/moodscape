import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: CheckInStore
    @State private var checkingIn = false
    @State private var showingSettings = false
    @State private var openStrategy: Strategy?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                checkInCard
                statsRow
                todaySection
                suggestionSection
            }
            .padding(20)
        }
        .background(Theme.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $checkingIn) {
            CheckInFlow().environmentObject(store)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView().environmentObject(store)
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

    // MARK: Sections

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                    .font(Theme.body(.caption).weight(.semibold))
                    .foregroundColor(Theme.tertiaryText)
                Text(greeting)
                    .font(Theme.title(32))
                    .foregroundColor(.white)
            }
            Spacer()
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
            .accessibilityLabel("Settings")
        }
        .padding(.top, 8)
    }

    private var checkInCard: some View {
        Button {
            checkingIn = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text("How are you\nfeeling?")
                    .font(Theme.title(34))
                    .foregroundColor(.black.opacity(0.85))
                    .multilineTextAlignment(.leading)
                Text(store.today.isEmpty ? "You haven't checked in yet today." : "Check in again. Feelings shift during the day.")
                    .font(Theme.body(.subheadline).weight(.medium))
                    .foregroundColor(.black.opacity(0.65))
                Spacer(minLength: 18)
                HStack {
                    Text("Check in")
                        .font(.system(.headline, design: .rounded))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 13)
                .background(Capsule().fill(Color.black.opacity(0.85)))
            }
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: 230, alignment: .topLeading)
            .background(MoodGradient())
        }
        .buttonStyle(PressableStyle())
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            stat(value: "\(store.streak)", label: "day streak", icon: "flame.fill")
            stat(value: "\(weekCheckIns.count)", label: "this week", icon: "calendar")
            stat(value: topEmotionThisWeek ?? "–", label: "most often", icon: "star.fill")
        }
    }

    private func stat(value: String, label: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.tertiaryText)
            Text(value)
                .font(Theme.title(20))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Theme.body(.caption))
                .foregroundColor(Theme.secondaryText)
        }
        .card(padding: 14)
    }

    @ViewBuilder
    private var todaySection: some View {
        let today = store.today
        if !today.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Today")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(today.reversed()) { checkIn in
                            if let emotion = checkIn.emotion {
                                VStack(spacing: 6) {
                                    EmotionTile(emotion: emotion, size: 78)
                                    Text(checkIn.date.timeText)
                                        .font(Theme.body(.caption))
                                        .foregroundColor(Theme.secondaryText)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var suggestionSection: some View {
        let quadrant = store.checkIns.first?.emotion?.quadrant ?? .green
        let suggestion = StrategyCatalog.suggestions(for: quadrant, count: 1).first
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Try this",
                subtitle: store.checkIns.isEmpty ? "A small thing to start with." : "Picked for your last check-in."
            )
            if let suggestion = suggestion {
                Button {
                    openStrategy = suggestion
                } label: {
                    StrategyRow(strategy: suggestion)
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    // MARK: Data

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hey, night owl"
        }
    }

    private var weekCheckIns: [CheckIn] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date()))
        return store.checkIns(since: start)
    }

    private var topEmotionThisWeek: String? {
        let counts = Dictionary(grouping: weekCheckIns, by: { $0.emotionName }).mapValues { $0.count }
        return counts.max { $0.value < $1.value }?.key
    }
}
