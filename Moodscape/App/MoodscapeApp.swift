import SwiftUI
import UIKit

@main
struct MoodscapeApp: App {
    @StateObject private var store = CheckInStore()

    init() {
        let background = UIColor(red: 0.055, green: 0.055, blue: 0.07, alpha: 1)

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = background
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab

        let roundedLarge = UIFont.systemFont(ofSize: 34, weight: .bold)
        let roundedSmall = UIFont.systemFont(ofSize: 17, weight: .semibold)
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = background
        nav.shadowColor = .clear
        nav.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: Self.rounded(roundedLarge)
        ]
        nav.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: Self.rounded(roundedSmall)
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav

        // iOS 15 List/Form/TextEditor have opaque UIKit backgrounds; clear them so our theme shows.
        UITableView.appearance().backgroundColor = .clear
        UITextView.appearance().backgroundColor = .clear
    }

    private static func rounded(_ font: UIFont) -> UIFont {
        guard let descriptor = font.fontDescriptor.withDesign(.rounded) else { return font }
        return UIFont(descriptor: descriptor, size: font.pointSize)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @EnvironmentObject private var store: CheckInStore

    var body: some View {
        if hasOnboarded {
            MainTabView()
        } else {
            OnboardingView()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: CheckInStore

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.closed.fill") }
            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.bar.fill") }
            ToolsView()
                .tabItem { Label("Tools", systemImage: "leaf.fill") }
        }
        .accentColor(.white)
    }
}
