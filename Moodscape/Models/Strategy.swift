import SwiftUI

struct BreathPhase: Hashable {
    let label: String
    let seconds: Double
    /// Circle size at the end of this phase, 0...1.
    let scale: Double
}

struct BreathingPattern: Hashable {
    let phases: [BreathPhase]
    let rounds: Int

    var cycleLength: Double { phases.reduce(0) { $0 + $1.seconds } }
    var totalLength: Double { cycleLength * Double(rounds) }

    struct Snapshot {
        let label: String
        let scale: Double
        let secondsLeftInPhase: Int
        let round: Int
        let finished: Bool
    }

    func state(at elapsed: Double) -> Snapshot {
        let resting = phases.last?.scale ?? 0.45
        guard elapsed >= 0, !phases.isEmpty, cycleLength > 0 else {
            return Snapshot(label: "Get comfortable", scale: resting, secondsLeftInPhase: 0, round: 0, finished: false)
        }
        if elapsed >= totalLength {
            return Snapshot(label: "Nice work", scale: resting, secondsLeftInPhase: 0, round: rounds, finished: true)
        }
        let round = Int(elapsed / cycleLength) + 1
        var t = elapsed.truncatingRemainder(dividingBy: cycleLength)
        var previousScale = resting
        for phase in phases {
            if t < phase.seconds {
                let progress = t / phase.seconds
                let eased = 0.5 - cos(progress * .pi) / 2
                let scale = previousScale + (phase.scale - previousScale) * eased
                let left = Int((phase.seconds - t).rounded(.up))
                return Snapshot(label: phase.label, scale: scale, secondsLeftInPhase: left, round: round, finished: false)
            }
            t -= phase.seconds
            previousScale = phase.scale
        }
        return Snapshot(label: "", scale: resting, secondsLeftInPhase: 0, round: round, finished: false)
    }
}

struct Strategy: Identifiable, Hashable {
    enum Category: String, CaseIterable, Identifiable {
        case breathe = "Breathe"
        case move = "Move"
        case think = "Think"
        case connect = "Connect"
        case rest = "Rest"
        case savor = "Savor"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .breathe: return "wind"
            case .move: return "figure.walk"
            case .think: return "brain.head.profile"
            case .connect: return "person.2.fill"
            case .rest: return "moon.fill"
            case .savor: return "sparkles"
            }
        }

        var tint: Color {
            switch self {
            case .breathe: return Color(red: 0.40, green: 0.80, blue: 0.85)
            case .move: return Color(red: 1.00, green: 0.58, blue: 0.30)
            case .think: return Color(red: 0.68, green: 0.55, blue: 1.00)
            case .connect: return Color(red: 1.00, green: 0.50, blue: 0.68)
            case .rest: return Color(red: 0.48, green: 0.55, blue: 1.00)
            case .savor: return Color(red: 1.00, green: 0.82, blue: 0.35)
            }
        }
    }

    let id: String
    let title: String
    let summary: String
    let category: Category
    let minutes: Int
    let quadrants: [Quadrant]
    let steps: [String]
    var breathing: BreathingPattern? = nil
}

enum StrategyCatalog {
    private static let inhale = "Breathe in"
    private static let exhale = "Breathe out"

    static let all: [Strategy] = [
        Strategy(
            id: "box-breathing", title: "Box breathing",
            summary: "Even four-count breaths that steady a racing mind.",
            category: .breathe, minutes: 2, quadrants: [.red, .blue],
            steps: [
                "Sit upright and let your shoulders drop.",
                "Breathe in through your nose for 4 counts.",
                "Hold gently for 4 counts.",
                "Breathe out slowly for 4 counts.",
                "Hold for 4 counts with your lungs empty, then start again."
            ],
            breathing: BreathingPattern(phases: [
                BreathPhase(label: inhale, seconds: 4, scale: 1.0),
                BreathPhase(label: "Hold", seconds: 4, scale: 1.0),
                BreathPhase(label: exhale, seconds: 4, scale: 0.45),
                BreathPhase(label: "Hold", seconds: 4, scale: 0.45)
            ], rounds: 6)
        ),
        Strategy(
            id: "long-exhale", title: "Long exhale",
            summary: "Breathing out for longer than you breathe in tells your body it's safe to slow down.",
            category: .breathe, minutes: 2, quadrants: [.red, .yellow],
            steps: [
                "Breathe in through your nose for 4 counts.",
                "Breathe out through pursed lips for 7 counts, like blowing through a straw.",
                "Keep going for about two minutes. Let the out-breath be slow and smooth."
            ],
            breathing: BreathingPattern(phases: [
                BreathPhase(label: inhale, seconds: 4, scale: 1.0),
                BreathPhase(label: exhale, seconds: 7, scale: 0.45)
            ], rounds: 10)
        ),
        Strategy(
            id: "wake-up-breaths", title: "Wake-up breaths",
            summary: "Quick, full breaths to lift low energy.",
            category: .breathe, minutes: 1, quadrants: [.blue],
            steps: [
                "Sit or stand tall.",
                "Take a quick, full breath in through your nose.",
                "Let it go just as quickly through your mouth.",
                "Keep a steady rhythm for about a minute. Stop if you feel light-headed."
            ],
            breathing: BreathingPattern(phases: [
                BreathPhase(label: inhale, seconds: 2, scale: 1.0),
                BreathPhase(label: exhale, seconds: 2, scale: 0.5)
            ], rounds: 15)
        ),
        Strategy(
            id: "grounding", title: "5-4-3-2-1 grounding",
            summary: "Pull your attention out of your head and into the room around you.",
            category: .rest, minutes: 3, quadrants: [.red],
            steps: [
                "Name 5 things you can see.",
                "Name 4 things you can feel: your feet on the floor, your clothes, the air.",
                "Name 3 things you can hear.",
                "Name 2 things you can smell.",
                "Name 1 thing you can taste.",
                "Take one slow breath and notice whether anything has shifted."
            ]
        ),
        Strategy(
            id: "name-it", title: "Name it to tame it",
            summary: "Putting a precise word to a feeling takes away some of its power.",
            category: .think, minutes: 3, quadrants: [.red, .blue],
            steps: [
                "Write down what happened in one or two sentences.",
                "Name the feeling as precisely as you can. The check-in grid can help.",
                "Rate how strong it is from 1 to 10.",
                "Ask yourself what this feeling wants you to know or do.",
                "Rate it again. It has often dropped a point or two."
            ]
        ),
        Strategy(
            id: "reframe", title: "Try another angle",
            summary: "Test the story you're telling yourself about what happened.",
            category: .think, minutes: 5, quadrants: [.red, .blue],
            steps: [
                "Write down the thought that's bothering you.",
                "List the evidence for it, then the evidence against it.",
                "Ask what you'd say to a friend who had this exact thought.",
                "Write a more balanced version of the thought.",
                "Read it back and notice how you feel now."
            ]
        ),
        Strategy(
            id: "kind-self-talk", title: "Kind self-talk",
            summary: "Talk to yourself the way you'd talk to a good friend.",
            category: .think, minutes: 3, quadrants: [.blue, .red],
            steps: [
                "Notice what you've been saying to yourself.",
                "Put a hand on your chest or wherever feels comforting.",
                "Say: \"This is hard right now. Plenty of people feel this way. I can be kind to myself.\"",
                "Ask what you need right now, and give yourself one small piece of it."
            ]
        ),
        Strategy(
            id: "worry-window", title: "Worry window",
            summary: "Give worries a set time so they don't take over the whole day.",
            category: .think, minutes: 10, quadrants: [.red],
            steps: [
                "Pick a 10-minute slot later today. Not right before bed.",
                "When a worry shows up before then, jot it down and tell yourself \"later\".",
                "When the window opens, go through the list. For each one, decide on a next step or let it go.",
                "When the 10 minutes are up, stop, even if you're not done."
            ]
        ),
        Strategy(
            id: "shake-it-out", title: "Shake it out",
            summary: "Burn off tense, jittery energy fast.",
            category: .move, minutes: 2, quadrants: [.red, .yellow],
            steps: [
                "Stand up with your feet hip-width apart.",
                "Shake out your hands for 20 seconds, then your arms.",
                "Shake each leg, then bounce gently on your heels.",
                "Finish with three slow breaths and notice how your body feels."
            ]
        ),
        Strategy(
            id: "walk", title: "Ten-minute walk",
            summary: "A short walk, outside if you can, shifts both your mood and your thinking.",
            category: .move, minutes: 10, quadrants: [.red, .blue, .yellow],
            steps: [
                "Head out without a destination. Leave your headphones off if you can.",
                "For the first few minutes, just notice your steps and your breathing.",
                "Then look around: notice colors, sounds, anything moving.",
                "On the way back, check in with yourself. What feels different?"
            ]
        ),
        Strategy(
            id: "stretch", title: "Gentle stretch",
            summary: "Wake up a stiff, tired body.",
            category: .move, minutes: 5, quadrants: [.blue, .green],
            steps: [
                "Roll your neck slowly, five times each way.",
                "Roll your shoulders back ten times.",
                "Reach both arms overhead and lean gently to each side.",
                "Fold forward and let your head hang for a few breaths.",
                "Sit and twist gently to each side."
            ]
        ),
        Strategy(
            id: "channel", title: "Channel the energy",
            summary: "Put high energy toward something you've been putting off.",
            category: .move, minutes: 15, quadrants: [.yellow, .red],
            steps: [
                "Pick one task you've been avoiding.",
                "Set a 15-minute timer.",
                "Start with the easiest part.",
                "When the timer ends, stop, or keep going if you're on a roll."
            ]
        ),
        Strategy(
            id: "reach-out", title: "Reach out",
            summary: "A small bit of contact helps when you feel low or alone.",
            category: .connect, minutes: 5, quadrants: [.blue, .red],
            steps: [
                "Think of one person who's easy to talk to.",
                "Send them a short message. It doesn't have to be about how you feel.",
                "If you can, plan a call or a time to see them."
            ]
        ),
        Strategy(
            id: "kindness", title: "Small kindness",
            summary: "Doing something nice for someone else lifts your own mood too.",
            category: .connect, minutes: 5, quadrants: [.blue, .green, .yellow],
            steps: [
                "Think of someone who could use a lift.",
                "Do one small thing: a thank-you, a compliment, some help, a funny photo.",
                "Notice how it feels afterwards."
            ]
        ),
        Strategy(
            id: "body-scan", title: "Body scan",
            summary: "Move your attention slowly through your body to release tension.",
            category: .rest, minutes: 8, quadrants: [.red, .green],
            steps: [
                "Lie down or sit comfortably and close your eyes.",
                "Bring your attention to your feet. Notice any tension and let it soften.",
                "Slowly move up through your legs, hips, belly, chest and back.",
                "Then your hands, arms, shoulders, neck, jaw and face.",
                "Finish by feeling your whole body breathing at once."
            ]
        ),
        Strategy(
            id: "wind-down", title: "Wind down",
            summary: "A short routine to help your mind slow down before sleep.",
            category: .rest, minutes: 15, quadrants: [.yellow, .green, .red],
            steps: [
                "Dim the lights and put your phone face down.",
                "Write down tomorrow's top three tasks so they're off your mind.",
                "Do a few rounds of long-exhale breathing.",
                "Read or listen to something calm until you feel sleepy."
            ]
        ),
        Strategy(
            id: "three-good-things", title: "Three good things",
            summary: "Write down three things that went well, and why.",
            category: .savor, minutes: 5, quadrants: [.yellow, .green, .blue],
            steps: [
                "Think back over today.",
                "Write down three things that went well. Small things count.",
                "For each one, write why it happened or what you did to help it happen."
            ]
        ),
        Strategy(
            id: "savor", title: "Savor this",
            summary: "Stretch a good moment out so it sticks.",
            category: .savor, minutes: 2, quadrants: [.yellow, .green],
            steps: [
                "Pause whatever you're doing.",
                "Notice exactly what feels good, and where you feel it in your body.",
                "Take a mental snapshot with as much detail as you can.",
                "Tell someone about it, or write it down."
            ]
        )
    ]

    static func strategies(for quadrant: Quadrant) -> [Strategy] {
        all.filter { $0.quadrants.contains(quadrant) }
    }

    /// A few suggestions for a quadrant that rotate day to day.
    static func suggestions(for quadrant: Quadrant, count: Int = 3, date: Date = Date()) -> [Strategy] {
        let pool = strategies(for: quadrant)
        guard !pool.isEmpty else { return [] }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        return (0..<min(count, pool.count)).map { pool[(day + $0) % pool.count] }
    }
}
