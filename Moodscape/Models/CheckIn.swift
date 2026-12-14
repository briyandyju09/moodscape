import Foundation

struct CheckIn: Codable, Identifiable, Hashable {
    var id: UUID
    var date: Date
    var emotionName: String
    var note: String
    var activities: [String]
    var people: [String]
    var places: [String]

    var emotion: Emotion? { EmotionCatalog.emotion(named: emotionName) }

    func tags(for kind: TagKind) -> [String] {
        switch kind {
        case .activity: return activities
        case .people: return people
        case .place: return places
        }
    }

    var allTags: [String] { activities + people + places }
}

enum TagKind: String, CaseIterable, Identifiable {
    case activity, people, place

    var id: String { rawValue }

    var prompt: String {
        switch self {
        case .activity: return "What are you doing?"
        case .people: return "Who are you with?"
        case .place: return "Where are you?"
        }
    }

    var label: String {
        switch self {
        case .activity: return "Doing"
        case .people: return "With"
        case .place: return "At"
        }
    }

    var icon: String {
        switch self {
        case .activity: return "figure.walk"
        case .people: return "person.2.fill"
        case .place: return "mappin.and.ellipse"
        }
    }

    var defaults: [String] {
        switch self {
        case .activity:
            return ["Working", "Studying", "Resting", "Exercising", "Eating", "Socializing",
                    "Commuting", "Hobbies", "Chores", "Screen time", "Gaming", "Self-care"]
        case .people:
            return ["Alone", "Friends", "Family", "Partner", "Coworkers", "Classmates", "Pets", "Strangers"]
        case .place:
            return ["Home", "Work", "School", "Outside", "Gym", "Traveling", "Someone's place", "Online"]
        }
    }
}
