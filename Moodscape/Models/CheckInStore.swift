import Foundation
import SwiftUI

/// Keeps every check-in in a JSON file on the device. Nothing is sent anywhere.
final class CheckInStore: ObservableObject {
    /// Newest first.
    @Published private(set) var checkIns: [CheckIn] = []

    private let fileURL: URL

    init(filename: String = "checkins.json") {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent(filename)
        load()
    }

    // MARK: Persistence

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let items = try? decoder.decode([CheckIn].self, from: data) {
            checkIns = items.sorted { $0.date > $1.date }
        }
    }

    private func persist() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(checkIns)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            print("Moodscape: failed to save check-ins: \(error)")
        }
    }

    // MARK: Editing

    func save(_ checkIn: CheckIn) {
        if let index = checkIns.firstIndex(where: { $0.id == checkIn.id }) {
            checkIns[index] = checkIn
        } else {
            checkIns.append(checkIn)
        }
        checkIns.sort { $0.date > $1.date }
        persist()
    }

    func delete(_ checkIn: CheckIn) {
        checkIns.removeAll { $0.id == checkIn.id }
        persist()
    }

    func deleteAll() {
        checkIns = []
        persist()
    }

    func checkIn(id: UUID) -> CheckIn? {
        checkIns.first { $0.id == id }
    }

    // MARK: Derived data

    var today: [CheckIn] {
        let calendar = Calendar.current
        return checkIns.filter { calendar.isDateInToday($0.date) }
    }

    func checkIns(since start: Date?) -> [CheckIn] {
        guard let start = start else { return checkIns }
        return checkIns.filter { $0.date >= start }
    }

    /// Consecutive days with at least one check-in, ending today (or yesterday, so the streak
    /// doesn't look broken before you've checked in today).
    var streak: Int {
        let calendar = Calendar.current
        let days = Set(checkIns.map { calendar.startOfDay(for: $0.date) })
        var day = calendar.startOfDay(for: Date())
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day),
                  days.contains(yesterday) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// Tags the person has typed themselves, most used first.
    func customTags(for kind: TagKind) -> [String] {
        var counts: [String: Int] = [:]
        for checkIn in checkIns {
            for tag in checkIn.tags(for: kind) where !kind.defaults.contains(tag) {
                counts[tag, default: 0] += 1
            }
        }
        return counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }.map { $0.key }
    }

    // MARK: Export

    func exportCSV() -> URL? {
        func escape(_ value: String) -> String {
            "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = .current
        var lines = ["date,emotion,quadrant,energy,pleasantness,activities,people,places,note"]
        for checkIn in checkIns.reversed() {
            let emotion = checkIn.emotion
            let fields = [
                formatter.string(from: checkIn.date),
                checkIn.emotionName,
                emotion?.quadrant.title ?? "",
                emotion.map { String($0.energy) } ?? "",
                emotion.map { String($0.pleasantness) } ?? "",
                checkIn.activities.joined(separator: "; "),
                checkIn.people.joined(separator: "; "),
                checkIn.places.joined(separator: "; "),
                checkIn.note
            ]
            lines.append(fields.map(escape).joined(separator: ","))
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("moodscape-check-ins.csv")
        do {
            try lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
