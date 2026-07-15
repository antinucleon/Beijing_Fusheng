import Foundation

struct LeaderboardEntry: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let name: String
    let score: Int
    let health: Int
    let reputationTitle: String
    let achievedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        score: Int,
        health: Int,
        reputationTitle: String,
        achievedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.score = score
        self.health = health
        self.reputationTitle = reputationTitle
        self.achievedAt = achievedAt
    }
}

struct LeaderboardCandidate: Identifiable, Equatable, Sendable {
    let id = UUID()
    let score: Int
    let health: Int
    let reputation: Int
    let rank: Int
    let honor: String
}

@MainActor
final class LeaderboardStore: ObservableObject {
    @Published private(set) var entries: [LeaderboardEntry]

    private let defaults: UserDefaults
    private let saveKey: String

    init(defaults: UserDefaults = .standard, saveKey: String = "beijing-fushengji.leaderboard.v1") {
        self.defaults = defaults
        self.saveKey = saveKey

        if let data = defaults.data(forKey: saveKey),
           let saved = try? JSONDecoder().decode([LeaderboardEntry].self, from: data),
           !saved.isEmpty {
            entries = Array(saved.sorted(by: Self.ranksBefore).prefix(10))
        } else {
            entries = Self.originalEntries
            persist()
        }
    }

    func qualifyingRank(for score: Int) -> Int? {
        guard score > 0 else { return nil }
        if let index = entries.firstIndex(where: { score >= $0.score }) {
            return index + 1
        }
        return entries.count < 10 ? entries.count + 1 : nil
    }

    @discardableResult
    func insert(name: String, score: Int, health: Int, reputation: Int) -> LeaderboardEntry? {
        guard qualifyingRank(for: score) != nil else { return nil }
        let cleanedName = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
        let entry = LeaderboardEntry(
            name: cleanedName.isEmpty ? "无名氏" : cleanedName,
            score: score,
            health: health,
            reputationTitle: Self.reputationTitle(for: reputation),
            achievedAt: Date()
        )
        entries.append(entry)
        entries.sort(by: Self.ranksBefore)
        entries = Array(entries.prefix(10))
        persist()
        return entry
    }

    func makeCandidate(score: Int, health: Int, reputation: Int) -> LeaderboardCandidate? {
        guard let rank = qualifyingRank(for: score) else { return nil }
        let honors = ["北京市优秀赚钱员", "北京十大杰出小青年", "京城最酷倒卖手", "京都捞钱大师", "北京第一金手指"]
        return LeaderboardCandidate(
            score: score,
            health: health,
            reputation: reputation,
            rank: rank,
            honor: honors.randomElement() ?? honors[0]
        )
    }

    static func reputationTitle(for reputation: Int) -> String {
        switch reputation {
        case 100...: "德高望重"
        case 90..<100: "杰出青年"
        case 80..<90: "一般般"
        case 60..<80: "不佳"
        case 40..<60: "争议人物"
        case 20..<40: "差"
        case 10..<20: "很差"
        default: "江湖唾弃"
        }
    }

    private static func ranksBefore(_ lhs: LeaderboardEntry, _ rhs: LeaderboardEntry) -> Bool {
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        // A newly achieved equal score goes before an older one, matching >=
        // in the original InsertScore loop.
        return (lhs.achievedAt ?? .distantPast) > (rhs.achievedAt ?? .distantPast)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: saveKey)
        }
    }

    static let originalEntries: [LeaderboardEntry] = [
        LeaderboardEntry(name: "赖皮张", score: 12_500_720, health: 98, reputationTitle: "争议人物"),
        LeaderboardEntry(name: "萧峰", score: 830_050, health: 100, reputationTitle: "杰出青年"),
        LeaderboardEntry(name: "二黑", score: 500_447, health: 78, reputationTitle: "德高望重"),
        LeaderboardEntry(name: "Andy Rocky", score: 239_403, health: 97, reputationTitle: "很差"),
        LeaderboardEntry(name: "li xing", score: 34_900, health: 35, reputationTitle: "江湖唾弃"),
        LeaderboardEntry(name: "li xing", score: 13_400, health: 100, reputationTitle: "江湖唾弃"),
        LeaderboardEntry(name: "li", score: 2_300, health: 77, reputationTitle: "不佳"),
        LeaderboardEntry(name: "li", score: 45, health: 12, reputationTitle: "杰出青年"),
        LeaderboardEntry(name: "li", score: 34, health: 100, reputationTitle: "一般般"),
        LeaderboardEntry(name: "li", score: 3, health: 100, reputationTitle: "杰出青年")
    ]
}
