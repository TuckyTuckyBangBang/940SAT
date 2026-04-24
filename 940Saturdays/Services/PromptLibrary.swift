import Foundation

enum AgeBand: String, Codable {
    case infantToddler, preschool, earlyElementary, tween, teen

    static func forAge(birthday: Date, now: Date = .now) -> AgeBand {
        let years = Calendar.current.dateComponents([.year], from: birthday, to: now).year ?? 0
        switch years {
        case ..<3: return .infantToddler
        case 3...5: return .preschool
        case 6...8: return .earlyElementary
        case 9...12: return .tween
        default: return .teen
        }
    }
}

private struct PromptSet: Codable {
    let infantToddler: [String]
    let preschool: [String]
    let earlyElementary: [String]
    let tween: [String]
    let teen: [String]

    func prompts(for band: AgeBand) -> [String] {
        switch band {
        case .infantToddler: return infantToddler
        case .preschool: return preschool
        case .earlyElementary: return earlyElementary
        case .tween: return tween
        case .teen: return teen
        }
    }
}

enum PromptLibrary {
    private static let cache: PromptSet = {
        guard
            let url = Bundle.main.url(forResource: "prompts", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let set = try? JSONDecoder().decode(PromptSet.self, from: data)
        else {
            return PromptSet(
                infantToddler: ["Sit on the floor at their level tonight."],
                preschool: ["What made you laugh today?"],
                earlyElementary: ["What's something you noticed today that nobody else did?"],
                tween: ["What are you curious about right now?"],
                teen: ["What's a question you wish adults would actually ask you?"]
            )
        }
        return set
    }()

    static func prompt(for birthday: Date, seed: Date = .now) -> String {
        let band = AgeBand.forAge(birthday: birthday, now: seed)
        let prompts = cache.prompts(for: band)
        guard !prompts.isEmpty else { return "Ask them about their day tonight." }

        let birthdayKey = UInt64(bitPattern: Int64(birthday.timeIntervalSince1970))
        var generator = SeededGenerator(seed: birthdayKey == 0 ? 1 : birthdayKey)
        let shuffled = prompts.shuffled(using: &generator)

        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: seed) ?? 1
        return shuffled[dayOfYear % shuffled.count]
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    init(seed: UInt64) {
        self.state = seed &+ 0x9E3779B97F4A7C15
    }

    mutating func next() -> UInt64 {
        state ^= state &<< 13
        state ^= state &>> 7
        state ^= state &<< 17
        return state
    }
}
