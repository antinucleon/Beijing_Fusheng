import Foundation
import SwiftUI

struct Product: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let shortName: String
    let symbol: String
    let basePrice: Int
    let priceRange: Int
    let category: String

    static let catalog: [Product] = [
        Product(id: 0, name: "进口香烟", shortName: "香烟", symbol: "smoke.fill", basePrice: 100, priceRange: 350, category: "消费品"),
        Product(id: 1, name: "走私汽车", shortName: "汽车", symbol: "car.side.fill", basePrice: 15_000, priceRange: 15_000, category: "大宗"),
        Product(id: 2, name: "盗版 VCD、游戏", shortName: "光碟", symbol: "opticaldisc.fill", basePrice: 5, priceRange: 50, category: "影音"),
        Product(id: 3, name: "假白酒（剧毒！）", shortName: "白酒", symbol: "wineglass.fill", basePrice: 1_000, priceRange: 2_500, category: "高风险"),
        Product(id: 4, name: "《上海小宝贝》（禁书）", shortName: "禁书", symbol: "book.closed.fill", basePrice: 5_000, priceRange: 9_000, category: "出版物"),
        Product(id: 5, name: "进口玩具", shortName: "玩具", symbol: "teddybear.fill", basePrice: 250, priceRange: 600, category: "消费品"),
        Product(id: 6, name: "水货手机", shortName: "手机", symbol: "phone.fill", basePrice: 750, priceRange: 750, category: "数码"),
        Product(id: 7, name: "伪劣化妆品", shortName: "化妆品", symbol: "sparkles", basePrice: 65, priceRange: 180, category: "消费品")
    ]
}

struct Location: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let line: String

    static let all: [Location] = [
        Location(id: 0, name: "建国门", line: "2号线"),
        Location(id: 1, name: "北京站", line: "2号线"),
        Location(id: 2, name: "西直门", line: "2号线"),
        Location(id: 3, name: "崇文门", line: "2号线"),
        Location(id: 4, name: "东直门", line: "2号线"),
        Location(id: 5, name: "复兴门", line: "1号线"),
        Location(id: 6, name: "积水潭", line: "2号线"),
        Location(id: 7, name: "长椿街", line: "2号线"),
        Location(id: 8, name: "公主坟", line: "1号线"),
        Location(id: 9, name: "苹果园", line: "1号线")
    ]
}

struct SubwayDiagram: Sendable {
    struct Point: Equatable, Sendable {
        let x: Double
        let y: Double
    }

    // The simplified network used by the original game UI. The west, middle,
    // and east columns form an orthogonal Line 2 loop; Line 1 crosses it from
    // 苹果园 through 复兴门 to 建国门.
    static let positions: [Int: Point] = [
        2: Point(x: 0.478, y: 0.19), // 西直门
        6: Point(x: 0.683, y: 0.19), // 积水潭
        4: Point(x: 0.891, y: 0.19), // 东直门
        9: Point(x: 0.096, y: 0.52), // 苹果园
        8: Point(x: 0.287, y: 0.52), // 公主坟
        5: Point(x: 0.478, y: 0.52), // 复兴门
        0: Point(x: 0.887, y: 0.52), // 建国门
        7: Point(x: 0.478, y: 0.82), // 长椿街
        3: Point(x: 0.687, y: 0.82), // 崇文门
        1: Point(x: 0.887, y: 0.82)  // 北京站
    ]

    static let line2Loop = [2, 6, 4, 0, 1, 3, 7, 5, 2]
    static let line1 = [9, 8, 5, 0]
    static let line2Segments = [(2, 6), (6, 4), (4, 0), (0, 1), (1, 3), (3, 7), (7, 5), (5, 2)]
    static let line1Segments = [(9, 8), (8, 5), (5, 0)]
}

struct Holding: Codable, Hashable, Sendable {
    var quantity: Int
    var averageCost: Int
}

enum NoticeKind: String, Codable, Sendable {
    case market
    case travel
    case warning
    case success
    case system

    var symbol: String {
        switch self {
        case .market: "chart.line.uptrend.xyaxis"
        case .travel: "tram.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .success: "checkmark.seal.fill"
        case .system: "sparkles"
        }
    }
}

enum HospitalCondition: String, Equatable, Sendable {
    case minor
    case serious
    case critical

    init(health: Int) {
        if health < 30 {
            self = .critical
        } else if health < 70 {
            self = .serious
        } else {
            self = .minor
        }
    }

    var artworkName: String { "hospital-\(rawValue)" }
}

enum ServiceReply: String, Identifiable, Equatable, Sendable {
    case hospitalHealthy = "hospital-healthy"
    case hospitalRefused = "hospital-refused"
    case agencyNoCash = "agency-no-cash"
    case agencyMaxed = "agency-maxed"
    case agencyCancelled = "agency-cancelled"
    case internetNoCash = "internet-no-cash"
    case internetLimit = "internet-limit"

    var id: String { rawValue }
    var artworkName: String { rawValue }

    var title: String {
        switch self {
        case .hospitalHealthy: "医院回复 · 无需治疗"
        case .hospitalRefused: "医院回复 · 拒绝治疗"
        case .agencyNoCash: "中介回复 · 现金不足"
        case .agencyMaxed: "中介回复 · 豪宅封顶"
        case .agencyCancelled: "中介回复 · 小心为妙"
        case .internetNoCash: "网吧回复 · 钱不够"
        case .internetLimit: "网吧回复 · 别再鬼混"
        }
    }

    var message: String {
        switch self {
        case .hospitalHealthy: "小护士笑咪咪地望着俺：\"大哥！神经科这边挂号。\""
        case .hospitalRefused: "医生说：\"钱不够哎！拒绝治疗。\""
        case .agencyNoCash: "中介说，您没有三万现金就想租房？一边凉快去！"
        case .agencyMaxed: "中介说，您的房子比局长的还大！还租房？"
        case .agencyCancelled: "呵！小心为妙！传闻北京有的租房中介公司很能骗人……"
        case .internetNoCash: "进网吧至少身上要带15元，呵呵，取钱再来。"
        case .internetLimit: "村长放出话来：你别总是在网吧里鬼混，快去做正经买卖！"
        }
    }

    var symbol: String {
        switch self {
        case .hospitalHealthy, .hospitalRefused: "cross.case.fill"
        case .agencyNoCash, .agencyMaxed, .agencyCancelled: "house.fill"
        case .internetNoCash, .internetLimit: "desktopcomputer"
        }
    }
}

enum PostOfficeReply: String, Identifiable, Equatable, Sendable {
    case poor
    case roleModel
    case donation
    case marriage
    case worship

    var id: String { rawValue }

    var title: String {
        switch self {
        case .poor: "村长来电 · 两手空空"
        case .roleModel: "村长来电 · 青年典范"
        case .donation: "村长来电 · 支援家乡"
        case .marriage: "村长来电 · 富豪提亲"
        case .worship: "村长来电 · 衣锦还乡"
        }
    }

    var message: String {
        switch self {
        case .poor: "村长嘿嘿笑道：“你没钱，有神经病！”"
        case .roleModel: "村长说：“您是农村年轻人的典范！”"
        case .donation: "村长朝俺点头：“兄弟，您想支援家乡1000元吗？”"
        case .marriage: "村长在电话中朝俺鞠躬：“富豪！我想把我女儿嫁给您。”……"
        case .worship: "村长在电话中朝俺下跪，说：“您简直是我亲爹！”"
        }
    }

    var artworkName: String { "post-office-\(rawValue)" }
}

struct GameNotice: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let day: Int
    let kind: NoticeKind
    let title: String
    let message: String
    // The original game assigns a specific WAV to each street event.
    // Optional keeps older save files decodable.
    let soundName: String?
    // Generated editorial artwork is optional so saves from earlier builds
    // remain decodable and ordinary activity notices stay lightweight.
    let artworkName: String?

    init(
        day: Int,
        kind: NoticeKind,
        title: String,
        message: String,
        soundName: String? = nil,
        artworkName: String? = nil
    ) {
        id = UUID()
        self.day = day
        self.kind = kind
        self.title = title
        self.message = message
        self.soundName = soundName
        self.artworkName = artworkName
    }
}

struct GameState: Codable, Equatable, Sendable {
    var day: Int = 0
    var cash: Int = 2_000
    var bank: Int = 0
    var debt: Int = 5_000
    var health: Int = 100
    var reputation: Int = 100
    var capacity: Int = 100
    var locationID: Int = -1
    var prices: [Int: Int] = [:]
    var previousPrices: [Int: Int] = [:]
    var holdings: [Int: Holding] = [:]
    var notices: [GameNotice] = []
    var isGameOver = false
    // Optional keeps save files made before the internet-cafe port decodable.
    var internetCafeVisits: Int? = 0
    // Hacking was an opt-in rule in the original setup dialog.
    var hackerActivityEnabled: Bool? = false
    var warnedAboutBookTrade: Bool? = false
    var warnedAboutLiquorTrade: Bool? = false
    // Prevents a finished save from being submitted more than once.
    var leaderboardRecorded: Bool? = false

    var occupiedCapacity: Int {
        holdings.values.reduce(0) { $0 + $1.quantity }
    }

    var availableCapacity: Int {
        max(0, capacity - occupiedCapacity)
    }

    var inventoryValue: Int {
        holdings.reduce(0) { partial, item in
            partial + item.value.quantity * (prices[item.key] ?? item.value.averageCost)
        }
    }

    var netWorth: Int {
        cash + bank + inventoryValue - debt
    }

    var daysRemaining: Int {
        max(0, 40 - day)
    }

    var internetCafeVisitCount: Int {
        internetCafeVisits ?? 0
    }

    var isHackerActivityEnabled: Bool {
        hackerActivityEnabled ?? false
    }

    var hasWarnedAboutBookTrade: Bool {
        warnedAboutBookTrade ?? false
    }

    var hasWarnedAboutLiquorTrade: Bool {
        warnedAboutLiquorTrade ?? false
    }

    var hasRecordedLeaderboardResult: Bool {
        leaderboardRecorded ?? false
    }

    var currentLocation: Location {
        Location.all.first(where: { $0.id == locationID })
            ?? Location(id: -1, name: "尚未选择地点", line: "")
    }
}

enum GameActionError: LocalizedError, Equatable {
    case invalidQuantity
    case unavailable
    case insufficientCash
    case insufficientStock
    case insufficientCapacity
    case insufficientFunds
    case notTradedHere
    case sameLocation
    case gameFinished
    case internetCafeNeedsCash
    case internetCafeLimit
    case hospitalNoTreatmentNeeded
    case hospitalRefusedForCash
    case agencyHouseMaxed
    case agencyNeedsCash

    var errorDescription: String? {
        switch self {
        case .invalidQuantity: "数量必须大于零。"
        case .unavailable: "这个商品今天没有出现在市场上。"
        case .insufficientCash: "现金不足，无法完成这笔交易。"
        case .insufficientStock: "持仓数量不足。"
        case .insufficientCapacity: "住处容量不足。"
        case .insufficientFunds: "余额不足。"
        case .notTradedHere: "哦？仿佛没有人在这里做这个商品的生意。"
        case .sameLocation: "请选择另一个地点。"
        case .gameFinished: "本局已经结束，请开始新游戏。"
        case .internetCafeNeedsCash: "进网吧至少身上要带15元，呵呵，取钱再来。"
        case .internetCafeLimit: "村长放出话来：你别总是在网吧里鬼混，快去做正经买卖！"
        case .hospitalNoTreatmentNeeded: "小护士笑咪咪地望着俺：\"大哥！神经科这边挂号。\""
        case .hospitalRefusedForCash: "医生说：\"钱不够哎！拒绝治疗。\""
        case .agencyHouseMaxed: "中介说，您的房子比局长的还大！还租房？"
        case .agencyNeedsCash: "中介说，您没有三万现金就想租房？一边凉快去！"
        }
    }
}

extension Int {
    var yuan: String {
        "¥" + formatted(.number.grouping(.automatic))
    }
}
