import Foundation
import UserNotifications

enum ReminderSlot: String, CaseIterable, Identifiable {
    case morning, afternoon, evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morning: return "Morning"
        case .afternoon: return "Afternoon"
        case .evening: return "Evening"
        }
    }

    var defaultMinutes: Int {
        switch self {
        case .morning: return 9 * 60
        case .afternoon: return 14 * 60
        case .evening: return 20 * 60
        }
    }

    var message: String {
        switch self {
        case .morning: return "How are you starting the day?"
        case .afternoon: return "Quick pause. How are you feeling right now?"
        case .evening: return "How was today? Take a moment to check in."
        }
    }

    var identifier: String { "reminder.\(rawValue)" }
}

final class ReminderManager: ObservableObject {
    static let shared = ReminderManager()

    @Published private(set) var authorization: UNAuthorizationStatus = .notDetermined

    private let defaults = UserDefaults.standard
    private let center = UNUserNotificationCenter.current()

    private init() {
        refreshStatus()
    }

    func isOn(_ slot: ReminderSlot) -> Bool {
        defaults.bool(forKey: "\(slot.identifier).on")
    }

    func minutes(_ slot: ReminderSlot) -> Int {
        defaults.object(forKey: "\(slot.identifier).minutes") as? Int ?? slot.defaultMinutes
    }

    func setOn(_ on: Bool, for slot: ReminderSlot) {
        objectWillChange.send()
        defaults.set(on, forKey: "\(slot.identifier).on")
        if on {
            requestAuthorization { [weak self] in self?.reschedule() }
        } else {
            reschedule()
        }
    }

    func setMinutes(_ minutes: Int, for slot: ReminderSlot) {
        objectWillChange.send()
        defaults.set(minutes, forKey: "\(slot.identifier).minutes")
        reschedule()
    }

    func refreshStatus() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async { self?.authorization = settings.authorizationStatus }
        }
    }

    func requestAuthorization(completion: (() -> Void)? = nil) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.refreshStatus()
                completion?()
            }
        }
    }

    func reschedule() {
        center.removePendingNotificationRequests(withIdentifiers: ReminderSlot.allCases.map { $0.identifier })
        for slot in ReminderSlot.allCases where isOn(slot) {
            let content = UNMutableNotificationContent()
            content.title = "Time to check in"
            content.body = slot.message
            content.sound = .default

            var components = DateComponents()
            components.hour = minutes(slot) / 60
            components.minute = minutes(slot) % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            center.add(UNNotificationRequest(identifier: slot.identifier, content: content, trigger: trigger))
        }
    }
}
