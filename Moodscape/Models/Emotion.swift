import SwiftUI

/// One word on the 10 × 10 grid. Row 0 is the highest energy; column 0 is the least pleasant.
struct Emotion: Identifiable, Hashable {
    let name: String
    let definition: String
    let row: Int
    let col: Int

    var id: String { name }

    /// 1 (lowest) ... 10 (highest)
    var energy: Int { 10 - row }
    /// 1 (least) ... 10 (most)
    var pleasantness: Int { col + 1 }

    var quadrant: Quadrant {
        switch (row < 5, col < 5) {
        case (true, true): return .red
        case (true, false): return .yellow
        case (false, true): return .blue
        case (false, false): return .green
        }
    }

    /// 0.11 near the center of the grid ... 1.0 at its edges.
    var intensity: Double {
        let dx = abs(Double(col) - 4.5) / 4.5
        let dy = abs(Double(row) - 4.5) / 4.5
        return min(1, max(dx, dy))
    }

    var color: Color { quadrant.color(intensity: intensity) }
}

enum EmotionCatalog {
    // Each row: five unpleasant words (left half) then five pleasant words (right half).
    // Rows 0–4 are high energy, rows 5–9 are low energy.
    private static let grid: [[(String, String)]] = [
        [
            ("Enraged", "Overcome by fierce, explosive anger."),
            ("Panicked", "Gripped by sudden, overwhelming fear."),
            ("Stressed", "Stretched thin by more demands than you can meet."),
            ("Jittery", "Shaky and on edge, unable to settle."),
            ("Shocked", "Jolted by something unexpected and upsetting."),
            ("Surprised", "Caught off guard by something unexpected, in a good way."),
            ("Upbeat", "Cheerful and positive about what's ahead."),
            ("Festive", "In the mood to celebrate."),
            ("Exhilarated", "Thrilled and rushing with energy."),
            ("Ecstatic", "Overflowing with joy.")
        ],
        [
            ("Livid", "So angry you're shaking."),
            ("Furious", "Full of intense, hot anger."),
            ("Frustrated", "Blocked from something you want or need."),
            ("Tense", "Tight in body and mind, braced for something."),
            ("Stunned", "So startled you can't quite react."),
            ("Hyper", "Buzzing with more energy than you can use."),
            ("Cheerful", "Light, bright and in good spirits."),
            ("Motivated", "Driven to act toward a goal."),
            ("Inspired", "Sparked by an idea, or by someone else."),
            ("Elated", "Lifted up by great happiness.")
        ],
        [
            ("Fuming", "Simmering with anger you're holding in."),
            ("Frightened", "Afraid of something that feels threatening."),
            ("Angry", "Strongly displeased by something that feels wrong or unfair."),
            ("Nervous", "Uneasy about something coming up."),
            ("Restless", "Unable to sit still or feel settled."),
            ("Energized", "Charged up and ready to go."),
            ("Lively", "Animated and full of life."),
            ("Excited", "Eagerly looking forward to something."),
            ("Optimistic", "Expecting things to work out."),
            ("Enthusiastic", "Keen and wholehearted about something.")
        ],
        [
            ("Anxious", "Worried about what might happen, often without a clear cause."),
            ("Apprehensive", "Expecting that something bad might happen."),
            ("Worried", "Turning a problem over and over in your mind."),
            ("Irritated", "Bothered by small things that keep adding up."),
            ("Annoyed", "Mildly bothered by something or someone."),
            ("Pleased", "Satisfied with how something turned out."),
            ("Focused", "Absorbed in what you're doing."),
            ("Happy", "Feeling good, glad and light."),
            ("Proud", "Good about something you, or someone close to you, did."),
            ("Thrilled", "Very excited and delighted.")
        ],
        [
            ("Repulsed", "Pushed away by something unpleasant."),
            ("Troubled", "Weighed on by a problem you can't shake."),
            ("Concerned", "Caring about something that might go wrong."),
            ("Uneasy", "A vague sense that something isn't right."),
            ("Peeved", "Slightly irked."),
            ("Amused", "Finding something funny or entertaining."),
            ("Joyful", "Full of deep, warm happiness."),
            ("Hopeful", "Believing something good is possible."),
            ("Playful", "In a fun, light-hearted mood."),
            ("Blissful", "Completely and peacefully happy.")
        ],
        [
            ("Ashamed", "Painfully aware of having done something wrong."),
            ("Glum", "Quietly gloomy."),
            ("Disappointed", "Let down when something didn't go as hoped."),
            ("Down", "Low in spirits."),
            ("Apathetic", "Not caring much about anything right now."),
            ("At Ease", "Comfortable and free of worry."),
            ("Easygoing", "Relaxed and going with the flow."),
            ("Content", "Happy enough with how things are."),
            ("Loving", "Feeling warmth and care for someone."),
            ("Fulfilled", "Satisfied that life feels meaningful.")
        ],
        [
            ("Pessimistic", "Expecting things to go badly."),
            ("Morose", "Sullen and gloomy."),
            ("Discouraged", "Losing the confidence or hope to keep going."),
            ("Sad", "Unhappy, often after a loss or letdown."),
            ("Bored", "Uninterested, with nothing holding your attention."),
            ("Calm", "Still and untroubled."),
            ("Secure", "Safe and steady."),
            ("Satisfied", "Your needs or wants have been met."),
            ("Grateful", "Thankful for something or someone."),
            ("Touched", "Moved by kindness or beauty.")
        ],
        [
            ("Alienated", "Cut off from the people around you."),
            ("Miserable", "Deeply unhappy and uncomfortable."),
            ("Lonely", "Wanting connection you don't have right now."),
            ("Disheartened", "Your enthusiasm has drained away."),
            ("Tired", "Running low and needing rest."),
            ("Relaxed", "Loose and free of tension."),
            ("Chill", "Laid back and unbothered."),
            ("Restful", "Pleasantly recovering."),
            ("Blessed", "Lucky for what you have."),
            ("Balanced", "Steady, with things in proportion.")
        ],
        [
            ("Despondent", "Without hope or courage."),
            ("Depressed", "Persistently low, heavy and empty."),
            ("Sullen", "Withdrawn and resentful."),
            ("Exhausted", "Completely worn out."),
            ("Fatigued", "Weary from effort."),
            ("Mellow", "Soft, gentle and unhurried."),
            ("Thoughtful", "Quietly reflective."),
            ("Peaceful", "Deeply calm inside."),
            ("Comfortable", "Physically and emotionally at ease."),
            ("Carefree", "Free from worries and responsibilities.")
        ],
        [
            ("Despairing", "Having lost all hope."),
            ("Hopeless", "Feeling that nothing will get better."),
            ("Desolate", "Bleak and utterly alone."),
            ("Spent", "With nothing left to give."),
            ("Drained", "Emptied of energy and emotion."),
            ("Sleepy", "Ready for sleep."),
            ("Complacent", "Unconcerned, maybe a little too settled."),
            ("Tranquil", "Serenely quiet."),
            ("Cozy", "Warm, snug and sheltered."),
            ("Serene", "Deeply, clearly calm.")
        ]
    ]

    static let all: [Emotion] = {
        var result: [Emotion] = []
        for (row, words) in grid.enumerated() {
            for (col, word) in words.enumerated() {
                result.append(Emotion(name: word.0, definition: word.1, row: row, col: col))
            }
        }
        return result
    }()

    private static let byName: [String: Emotion] = {
        var map: [String: Emotion] = [:]
        for emotion in all { map[emotion.name] = emotion }
        return map
    }()

    static func emotion(named name: String) -> Emotion? { byName[name] }

    static func emotion(row: Int, col: Int) -> Emotion { all[row * 10 + col] }

    static func emotions(in quadrant: Quadrant) -> [Emotion] {
        all.filter { $0.quadrant == quadrant }
    }
}
