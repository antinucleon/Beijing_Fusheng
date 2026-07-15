import Foundation

struct SeededGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        return value ^ (value >> 31)
    }
}

struct OriginalMarketEvent: Sendable {
    let frequency: Int
    let message: String
    let productID: Int
    let multiplier: Int
    let divisor: Int
    let giftQuantity: Int
}

struct OriginalHealthEvent: Sendable {
    let frequency: Int
    let message: String
    let damage: Int
    let soundName: String
}

struct OriginalPropertyEvent: Sendable {
    let frequency: Int
    let message: String
    let ratio: Int
}

enum OriginalEvents {
    // SelectionDlg.cpp: gameMessages, in the source's exact evaluation order.
    static let market: [OriginalMarketEvent] = [
        .init(frequency: 170, message: "专家提议提高大学生“动手素质”，进口玩具颇受欢迎！", productID: 5, multiplier: 2, divisor: 0, giftQuantity: 0),
        .init(frequency: 139, message: "有人自豪地说：生病不用打针吃药，喝假白酒（剧毒）就可以！", productID: 3, multiplier: 3, divisor: 0, giftQuantity: 0),
        .init(frequency: 100, message: "医院的秘密报告：“《上海小宝贝》功效甚过伟哥”！", productID: 4, multiplier: 5, divisor: 0, giftQuantity: 0),
        .init(frequency: 41, message: "文盲说：“2000年诺贝尔文学奖？呸！不如盗版VCD港台片。”", productID: 2, multiplier: 4, divisor: 0, giftQuantity: 0),
        .init(frequency: 37, message: "《北京经济小报》社论：“走私汽车大力推进汽车消费！”", productID: 1, multiplier: 3, divisor: 0, giftQuantity: 0),
        .init(frequency: 23, message: "《北京真理报》社论：“提倡爱美，落到实处”，伪劣化妆品大受欢迎！", productID: 7, multiplier: 4, divisor: 0, giftQuantity: 0),
        .init(frequency: 37, message: "8858.com电子书店也不敢卖《上海小宝贝》，黑市一册可卖天价！", productID: 4, multiplier: 8, divisor: 0, giftQuantity: 0),
        .init(frequency: 15, message: "谢不疯在晚会上说：“我酷！我使用伪劣化妆品！”，伪劣化妆品供不应求！", productID: 7, multiplier: 7, divisor: 0, giftQuantity: 0),
        .init(frequency: 40, message: "北京有人狂饮山西假酒，可以卖出天价！", productID: 3, multiplier: 7, divisor: 0, giftQuantity: 0),
        .init(frequency: 29, message: "北京的大学生们开始找工作，水货手机大受欢迎！！", productID: 6, multiplier: 7, divisor: 0, giftQuantity: 0),
        .init(frequency: 35, message: "北京的富人疯狂地购买走私汽车！价格狂升！", productID: 1, multiplier: 8, divisor: 0, giftQuantity: 0),
        .init(frequency: 17, message: "市场上充斥着来自福建的走私香烟！", productID: 0, multiplier: 0, divisor: 8, giftQuantity: 0),
        .init(frequency: 24, message: "北京的孩子们都忙于上网学习，进口玩具没人愿意买。", productID: 5, multiplier: 0, divisor: 5, giftQuantity: 0),
        .init(frequency: 18, message: "盗版业十分兴旺，“中国硅谷”——中关村全是卖盗版VCD的村姑！", productID: 2, multiplier: 0, divisor: 8, giftQuantity: 0),
        .init(frequency: 160, message: "厦门的老同学资助俺两部走私汽车！发了！！", productID: 1, multiplier: 0, divisor: 0, giftQuantity: 2),
        .init(frequency: 45, message: "工商局扫荡后，俺在黑暗角落里发现了老乡丢失的进口香烟。", productID: 0, multiplier: 0, divisor: 0, giftQuantity: 6),
        .init(frequency: 35, message: "俺老乡回家前把一些山西假白酒（剧毒）给俺！", productID: 3, multiplier: 0, divisor: 0, giftQuantity: 4),
        .init(frequency: 140, message: "媒体报道：又有日本出口到中国的产品出事了！出事后日本人死不认帐，拒绝赔偿。村长得知此消息，托人把他用的水货手机（无任何厂商标识）硬卖给您，收您2500元。", productID: 6, multiplier: 0, divisor: 0, giftQuantity: 1)
    ]

    static let health: [OriginalHealthEvent] = [
        .init(frequency: 117, message: "大街上两个流氓打了俺！", damage: 3, soundName: "kill"),
        .init(frequency: 157, message: "俺在过街地道被人打了蒙棍！", damage: 20, soundName: "death"),
        .init(frequency: 21, message: "工商局的追俺超过三个胡同。", damage: 1, soundName: "dog"),
        .init(frequency: 100, message: "北京拥挤的交通让俺心焦！", damage: 1, soundName: "harley"),
        .init(frequency: 35, message: "开小巴的打俺一耳光！", damage: 1, soundName: "hit"),
        .init(frequency: 313, message: "一群民工打了俺！", damage: 10, soundName: "flee"),
        .init(frequency: 120, message: "附近胡同的一个小青年砸俺一砖头！", damage: 5, soundName: "death"),
        .init(frequency: 29, message: "附近写字楼一个假保安用电棍电击俺！", damage: 3, soundName: "el"),
        .init(frequency: 43, message: "北京臭黑的小河熏着我了！", damage: 1, soundName: "vomit"),
        .init(frequency: 45, message: "守自行车的王大婶嘲笑俺没北京户口！", damage: 1, soundName: "level"),
        .init(frequency: 48, message: "北京高温40度！俺热……", damage: 1, soundName: "lan"),
        .init(frequency: 33, message: "申奥添了新风景，北京又来沙尘暴！", damage: 1, soundName: "breath")
    ]

    static let property: [OriginalPropertyEvent] = [
        .init(frequency: 60, message: "俺怜悯地铁口扮演成乞丐的老太太。", ratio: 10),
        .init(frequency: 125, message: "一个汉子在街头拦住俺：“哥们，给点钱用！”", ratio: 10),
        .init(frequency: 100, message: "一个大个子碰了俺一下，说：“别挤了！”", ratio: 40),
        .init(frequency: 65, message: "三个带红袖章的老太太揪住俺：“你是外地人？罚款！”", ratio: 20),
        .init(frequency: 35, message: "两个猛男揪住俺：“交长话附加费、上网费。”", ratio: 15),
        .init(frequency: 27, message: "副主任说：“办经商证？晚上不要去我家给我送钱哦。”", ratio: 10),
        .init(frequency: 40, message: "北京空气污染得厉害，俺去氧吧吸氧……", ratio: 5)
    ]

    static let collapseDetails = [
        "发廊里", "早点摊上", "报摊上", "烤羊肉摊上", "公共汽车里", "人力车上", "女厕所里",
        "男厕所里", "电话亭里", "三陪女怀里", "出租车里", "小巴里", "美容院里", "小商亭里",
        "小商场门口", "民工脚下", "无照游商摊里", "草地上", "电线杆顶端", "小饭馆里", "马路边",
        "人行道上", "街心公园里", "广告牌下", "公共汽车站里", "长途汽车站里", "卖盗版游戏的旁边",
        "网络公司尸体旁边", "行骗的知本家旁边"
    ]
}

struct GameSession: Sendable {
    private(set) var state: GameState
    private var generator: SeededGenerator

    init(state: GameState? = nil, seed: UInt64 = UInt64.random(in: 1...UInt64.max)) {
        let isNewGame = state == nil
        self.state = state ?? GameState()
        generator = SeededGenerator(seed: seed)

        if self.state.prices.isEmpty {
            generateMarket(omitting: 3)
            if isNewGame {
                // OnInitDialog calls HandleCashAndDebt before the first turn.
                self.state.debt += self.state.debt / 10
                self.state.bank += self.state.bank / 100
            }
            appendNotice(
                kind: .system,
                title: "抵达北京",
                message: "你有 40 天时间。穿梭市场、低买高卖，并在离开前还清债务。"
            )
        }
    }

    mutating func buy(productID: Int, quantity: Int) throws {
        try ensureActive()
        guard quantity > 0 else { throw GameActionError.invalidQuantity }
        guard let price = state.prices[productID] else { throw GameActionError.unavailable }
        guard state.availableCapacity >= quantity else { throw GameActionError.insufficientCapacity }
        let cost = price * quantity
        guard state.cash >= cost else { throw GameActionError.insufficientCash }

        let old = state.holdings[productID] ?? Holding(quantity: 0, averageCost: 0)
        let newQuantity = old.quantity + quantity
        let averageCost = ((old.averageCost * old.quantity) + cost) / newQuantity
        state.holdings[productID] = Holding(quantity: newQuantity, averageCost: averageCost)
        state.cash -= cost
        appendNotice(kind: .success, title: "买入成交", message: "买入 \(productName(productID)) × \(quantity)，支出 \(cost.yuan)。", soundName: "buy")
    }

    mutating func sell(productID: Int, quantity: Int) throws {
        try ensureActive()
        guard quantity > 0 else { throw GameActionError.invalidQuantity }
        guard let price = state.prices[productID] else { throw GameActionError.notTradedHere }
        guard let old = state.holdings[productID], old.quantity >= quantity else {
            throw GameActionError.insufficientStock
        }

        let proceeds = price * quantity
        let remaining = old.quantity - quantity
        if remaining == 0 {
            state.holdings.removeValue(forKey: productID)
        } else {
            state.holdings[productID] = Holding(quantity: remaining, averageCost: old.averageCost)
        }
        state.cash += proceeds

        if productID == 4 {
            state.reputation = max(0, state.reputation - 7)
            if !state.hasWarnedAboutBookTrade {
                state.warnedAboutBookTrade = true
                appendNotice(kind: .warning, title: "名声下降", message: "买卖《上海小宝贝》（禁书），污染社会，俺的名声变坏了啊！")
            }
        } else if productID == 3 {
            state.reputation = max(0, state.reputation - 10)
            if !state.hasWarnedAboutLiquorTrade {
                state.warnedAboutLiquorTrade = true
                appendNotice(kind: .warning, title: "名声下降", message: "买卖假白酒（剧毒！），污染社会，俺的名声变坏了啊！")
            }
        }
        // Keep the transaction as the newest item so the original money.wav
        // still plays even when the first restricted-goods warning also opens.
        appendNotice(kind: .success, title: "卖出成交", message: "卖出 \(productName(productID)) × \(quantity)，收入 \(proceeds.yuan)。", soundName: "money")
    }

    func validateInternetCafeEntry() throws {
        try ensureActive()
        guard state.internetCafeVisitCount < 3 else { throw GameActionError.internetCafeLimit }
        guard state.cash >= 15 else { throw GameActionError.internetCafeNeedsCash }
    }

    mutating func visitInternetCafe() throws {
        try validateInternetCafeEntry()
        state.internetCafeVisits = state.internetCafeVisitCount + 1
        let earnings = Int.random(in: 1...10, using: &generator)
        state.cash += earnings
        appendNotice(
            kind: .success,
            title: "街头网吧",
            message: "感谢电信改革，可以免费上网！还挣了美国网络广告费\(earnings)元，嘿嘿！",
            artworkName: "internet-visit\(state.internetCafeVisitCount)"
        )
    }

    mutating func travel(to locationID: Int) throws {
        try ensureActive()
        guard locationID != state.locationID else { throw GameActionError.sameLocation }
        guard Location.all.contains(where: { $0.id == locationID }) else { throw GameActionError.unavailable }

        state.previousPrices = state.prices
        state.locationID = locationID
        state.day += 1

        let allGoodsAppear = state.day >= 39
        generateMarket(omitting: allGoodsAppear ? 0 : 3)
        state.debt += state.debt / 10
        state.bank += state.bank / 100
        appendNotice(
            kind: .travel,
            title: "抵达 \(state.currentLocation.name)",
            message: "债务增加 10%，银行存款增加 1%。"
        )

        applyMarketEventsIfTriggered()
        applyHealthEventIfTriggered()
        applyLowHealthConsequences()
        applyPropertyEventIfTriggered()
        applyHackerEventIfTriggered()

        if state.debt > 100_000 {
            state.health -= 30
            appendNotice(
                kind: .warning,
                title: "欠债过多",
                message: "俺欠钱太多，村长叫一群老乡揍了俺一顿！俺的健康减少了30点。",
                soundName: "kill",
                artworkName: "street-danger"
            )
        }

        if state.health < 0 {
            finishGame(reason: "俺倒在街头，身边日记本上写着：“北京，我将再来！”", soundName: "death")
        } else if state.day >= 40 {
            finishGame(reason: "俺已经在北京40天了，该回去结婚去了。系统替我卖了剩余货物。", soundName: "Airport")
        } else if state.day == 39 {
            appendNotice(kind: .warning, title: "归期将近", message: "俺明天回家乡，快把全部货物卖掉。")
        }
    }

    mutating func deposit(_ amount: Int) throws {
        try ensureActive()
        guard amount > 0 else { throw GameActionError.invalidQuantity }
        guard state.cash >= amount else { throw GameActionError.insufficientCash }
        state.cash -= amount
        state.bank += amount
        appendNotice(
            kind: .success,
            title: "银行存钱",
            message: "存入 \(amount) 元。",
            artworkName: "bank-deposit"
        )
    }

    mutating func withdraw(_ amount: Int) throws {
        try ensureActive()
        guard amount > 0 else { throw GameActionError.invalidQuantity }
        guard state.bank >= amount else { throw GameActionError.insufficientFunds }
        state.bank -= amount
        state.cash += amount
        appendNotice(
            kind: .success,
            title: "银行取钱",
            message: "取出 \(amount) 元。",
            artworkName: "bank-withdraw"
        )
    }

    mutating func repay(_ amount: Int) throws {
        try ensureActive()
        guard amount > 0 else { throw GameActionError.invalidQuantity }
        guard state.cash >= amount else { throw GameActionError.insufficientCash }
        let actual = min(amount, state.debt)
        state.cash -= actual
        state.debt -= actual
        appendNotice(
            kind: .success,
            title: "给村长还钱",
            message: "还了 \(actual) 元，余债 \(state.debt) 元。",
            artworkName: "service-post-office"
        )
    }

    func postOfficeReplyWhenDebtFree() -> PostOfficeReply? {
        guard state.debt == 0 else { return nil }
        let wealth = state.cash + state.bank
        if wealth < 1_000 {
            return .poor
        } else if wealth < 100_000, wealth > 1_000 {
            return .donation
        } else if wealth < 10_000_000, wealth > 100_000 {
            return .marriage
        } else if wealth > 10_000_000 {
            return .worship
        } else {
            return .roleModel
        }
    }

    func postOfficeMessageWhenDebtFree() -> String? {
        postOfficeReplyWhenDebtFree()?.message
    }

    mutating func heal(points: Int) throws {
        try ensureActive()
        guard state.health < 100 else { throw GameActionError.hospitalNoTreatmentNeeded }
        guard points > 0, points <= 100 - state.health else { throw GameActionError.invalidQuantity }
        let cost = points * 3_500
        guard state.cash >= cost else { throw GameActionError.hospitalRefusedForCash }
        state.cash -= cost
        state.health += points
        appendNotice(
            kind: .success,
            title: "医院治疗",
            message: "恢复 \(points) 点健康，花费 \(cost) 元。",
            artworkName: "hospital-recovered"
        )
    }

    func houseAgencyOfferMessage() throws -> String {
        try ensureActive()
        guard state.capacity < 140 else { throw GameActionError.agencyHouseMaxed }
        guard state.cash >= 30_000 else { throw GameActionError.agencyNeedsCash }
        let advertisedCost = state.cash > 30_000 ? state.cash / 2 : 20_000
        return "您花费\(advertisedCost)元，可以租能放\(state.capacity + 10)个物品的房子。"
    }

    mutating func rentLargerHouse() throws {
        _ = try houseAgencyOfferMessage()
        if state.cash <= 30_000 {
            state.cash -= 25_000
        } else {
            state.cash = state.cash / 2
            state.cash -= 2_000
        }
        state.capacity += 10
        appendNotice(
            kind: .success,
            title: "租房中介",
            message: "我的房子可以放\(state.capacity)个物品了！可是，好象中介公司骗了我一些钱……",
            artworkName: "agency-success"
        )
    }

    mutating func markLeaderboardRecorded() {
        state.leaderboardRecorded = true
    }

    @discardableResult
    mutating func applyMarketEvent(at index: Int) -> Bool {
        guard OriginalEvents.market.indices.contains(index) else { return true }
        let event = OriginalEvents.market[index]
        guard let oldPrice = state.prices[event.productID] else { return true }

        let artworkName: String
        if index == OriginalEvents.market.count - 1 {
            artworkName = "money-loss"
        } else if event.giftQuantity > 0 {
            artworkName = "lucky-find"
        } else if event.divisor > 0 {
            artworkName = "market-crash"
        } else {
            artworkName = "market-boom"
        }
        appendNotice(kind: .market, title: "北京新闻", message: event.message, artworkName: artworkName)
        if index == OriginalEvents.market.count - 1 {
            state.debt += 2_500
        }
        if event.multiplier > 0 {
            state.prices[event.productID] = oldPrice * event.multiplier
        } else if event.divisor > 0 {
            let dividedPrice = oldPrice / event.divisor
            if dividedPrice == 0 {
                // The original uses zero as the unavailable sentinel, and the
                // list view consequently hides the product.
                state.prices.removeValue(forKey: event.productID)
            } else {
                state.prices[event.productID] = dividedPrice
            }
        }

        guard event.giftQuantity > 0 else { return true }
        let addCount = min(event.giftQuantity, state.availableCapacity)
        guard addCount > 0 else {
            appendNotice(
                kind: .warning,
                title: "出租屋已满",
                message: "可惜！俺租的房子太小，只能放\(state.capacity)个物品。",
                artworkName: "lucky-find"
            )
            return false
        }

        if var holding = state.holdings[event.productID] {
            // The source preserves the displayed average purchase price for a gift.
            holding.quantity += addCount
            state.holdings[event.productID] = holding
        } else {
            state.holdings[event.productID] = Holding(quantity: addCount, averageCost: 0)
        }
        return true
    }

    mutating func applyHealthEvent(at index: Int) {
        guard OriginalEvents.health.indices.contains(index) else { return }
        let event = OriginalEvents.health[index]
        state.health -= event.damage
        appendNotice(
            kind: .warning,
            title: "我在北京的岁月",
            message: "\(event.message)俺的健康减少了\(event.damage)点。",
            soundName: event.soundName,
            artworkName: "street-danger"
        )
    }

    mutating func applyPropertyEvent(at index: Int) {
        guard OriginalEvents.property.indices.contains(index) else { return }
        let event = OriginalEvents.property[index]
        if index == 4 || index == 5 {
            guard state.bank > 0 else { return }
            state.bank = (state.bank / 100) * (100 - event.ratio)
            appendNotice(
                kind: .warning,
                title: "存款损失",
                message: "\(event.message)俺的存款减少了\(event.ratio)%，哎呀！",
                artworkName: "money-loss"
            )
        } else {
            state.cash = (state.cash / 100) * (100 - event.ratio)
            appendNotice(
                kind: .warning,
                title: "银子损失",
                message: "\(event.message)俺的银子减少了\(event.ratio)%。",
                artworkName: "money-loss"
            )
        }
    }

    mutating func applyHackerEvent(bankChangeDivisor: Int, shouldDecrease: Bool) {
        guard state.bank >= 1_000 else { return }
        let amount = state.bank / max(1, bankChangeDivisor)
        if shouldDecrease {
            state.bank -= amount
            appendNotice(kind: .warning, title: "黑客入侵", message: "黑客入侵银行网络，疯狂修改数据库，我的存款减少了\(amount)。", artworkName: "money-loss")
        } else {
            state.bank += amount
            appendNotice(kind: .warning, title: "黑客入侵", message: "黑客入侵银行网络，疯狂修改数据库，我的存款增加了\(amount)。", artworkName: "lucky-find")
        }
    }

    private mutating func generateMarket(omitting count: Int) {
        var prices: [Int: Int] = [:]
        for product in Product.catalog {
            prices[product.id] = product.basePrice + Int.random(in: 0..<product.priceRange, using: &generator)
        }

        // Original code picks an ID once per omission and permits duplicates.
        for _ in 0..<min(count, Product.catalog.count) {
            prices.removeValue(forKey: Int.random(in: 0..<Product.catalog.count, using: &generator))
        }
        state.prices = prices
    }

    private mutating func applyMarketEventsIfTriggered() {
        for index in OriginalEvents.market.indices {
            let event = OriginalEvents.market[index]
            guard randomModulo(upperBound: 950, divisor: event.frequency) == 0 else { continue }
            guard state.prices[event.productID] != nil else { continue }
            if !applyMarketEvent(at: index) { return }
        }
    }

    private mutating func applyHealthEventIfTriggered() {
        for index in OriginalEvents.health.indices {
            let event = OriginalEvents.health[index]
            if randomModulo(upperBound: 1_000, divisor: event.frequency) == 0 {
                applyHealthEvent(at: index)
                break
            }
        }
    }

    private mutating func applyLowHealthConsequences() {
        if state.health < 85, state.daysRemaining > 3 {
            let delayDays = 1 + Int.random(in: 0..<2, using: &generator)
            let bill = delayDays * (1_000 + Int.random(in: 0..<8_500, using: &generator))
            let detail = OriginalEvents.collapseDetails.randomElement(using: &generator) ?? "马路边"
            let location = state.currentLocation.name
            state.debt += bill
            state.health = min(100, state.health + 10)
            state.day += delayDays
            appendNotice(
                kind: .warning,
                title: "被迫住院",
                message: "好心的市民把我抬到医院，医生让我治疗\(delayDays)天。由于不注意身体，我被人发现昏迷在\(location)附近的\(detail)。村长让人为我垫付了住院费用\(bill)元。",
                artworkName: "street-danger"
            )
        } else if state.health < 20, state.health > 0 {
            appendNotice(kind: .warning, title: "健康危机", message: "俺的健康……健康危机……快去医……", artworkName: "street-danger")
        }
    }

    private mutating func applyPropertyEventIfTriggered() {
        for index in OriginalEvents.property.indices {
            let event = OriginalEvents.property[index]
            if randomModulo(upperBound: 1_000, divisor: event.frequency) == 0 {
                applyPropertyEvent(at: index)
                break
            }
        }
    }

    private mutating func applyHackerEventIfTriggered() {
        guard state.isHackerActivityEnabled,
              randomModulo(upperBound: 1_000, divisor: 25) == 0,
              state.bank >= 1_000 else { return }

        if state.bank > 100_000 {
            let divisor = 2 + Int.random(in: 0..<20, using: &generator)
            let decreases = Int.random(in: 0..<20, using: &generator) % 3 != 0
            applyHackerEvent(bankChangeDivisor: divisor, shouldDecrease: decreases)
        } else {
            let divisor = 1 + Int.random(in: 0..<15, using: &generator)
            applyHackerEvent(bankChangeDivisor: divisor, shouldDecrease: false)
        }
    }

    private mutating func finishGame(reason: String, soundName: String) {
        for (id, holding) in state.holdings {
            let fallback = Product.catalog.first(where: { $0.id == id })?.basePrice ?? holding.averageCost
            state.cash += holding.quantity * (state.prices[id] ?? fallback)
        }
        state.holdings.removeAll()
        state.isGameOver = true
        appendNotice(kind: .system, title: "本局结束", message: "\(reason) 最终净资产 \(state.netWorth.yuan)。", soundName: soundName)
    }

    private func ensureActive() throws {
        if state.isGameOver { throw GameActionError.gameFinished }
    }

    private func productName(_ id: Int) -> String {
        Product.catalog.first(where: { $0.id == id })?.name ?? "未知商品"
    }

    private mutating func randomModulo(upperBound: Int, divisor: Int) -> Int {
        Int.random(in: 0..<upperBound, using: &generator) % divisor
    }

    private mutating func appendNotice(
        kind: NoticeKind,
        title: String,
        message: String,
        soundName: String? = nil,
        artworkName: String? = nil
    ) {
        state.notices.insert(
            GameNotice(
                day: state.day,
                kind: kind,
                title: title,
                message: message,
                soundName: soundName,
                artworkName: artworkName
            ),
            at: 0
        )
        state.notices = Array(state.notices.prefix(80))
    }
}

@MainActor
final class GameStore: ObservableObject {
    @Published private(set) var state: GameState
    @Published var presentedError: String?
    @Published var eventPulse: Float = 0
    @Published private(set) var pendingEventNotices: [GameNotice] = []

    private var session: GameSession
    private let saveKey = "beijing-fushengji.save.v1"

    init(loadSavedGame: Bool = true, seed: UInt64? = nil) {
        let restored: GameState?
        if loadSavedGame,
           let data = UserDefaults.standard.data(forKey: saveKey) {
            restored = try? JSONDecoder().decode(GameState.self, from: data)
        } else {
            restored = nil
        }
        session = GameSession(state: restored, seed: seed ?? UInt64.random(in: 1...UInt64.max))
        state = session.state
    }

    @discardableResult
    func buy(productID: Int, quantity: Int) -> Bool {
        perform { try $0.buy(productID: productID, quantity: quantity) }
    }

    @discardableResult
    func sell(productID: Int, quantity: Int) -> Bool {
        perform { try $0.sell(productID: productID, quantity: quantity) }
    }

    @discardableResult
    func travel(to locationID: Int) -> Bool {
        perform(pulse: true) { try $0.travel(to: locationID) }
    }

    @discardableResult
    func deposit(_ amount: Int) -> Bool {
        perform { try $0.deposit(amount) }
    }

    @discardableResult
    func withdraw(_ amount: Int) -> Bool {
        perform { try $0.withdraw(amount) }
    }

    @discardableResult
    func repay(_ amount: Int) -> Bool {
        perform { try $0.repay(amount) }
    }

    @discardableResult
    func heal(points: Int) -> Bool {
        perform { try $0.heal(points: points) }
    }

    func postOfficeMessageWhenDebtFree() -> String? {
        session.postOfficeMessageWhenDebtFree()
    }

    func postOfficeReplyWhenDebtFree() -> PostOfficeReply? {
        session.postOfficeReplyWhenDebtFree()
    }

    func houseAgencyOfferMessage() -> String? {
        do {
            let message = try session.houseAgencyOfferMessage()
            presentedError = nil
            return message
        } catch {
            presentedError = error.localizedDescription
            return nil
        }
    }

    @discardableResult
    func rentLargerHouse() -> Bool {
        perform { try $0.rentLargerHouse() }
    }

    func canEnterInternetCafe() -> Bool {
        do {
            try session.validateInternetCafeEntry()
            presentedError = nil
            return true
        } catch {
            presentedError = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func visitInternetCafe() -> Bool {
        perform { try $0.visitInternetCafe() }
    }

    func dismissPendingEvent() {
        guard !pendingEventNotices.isEmpty else { return }
        pendingEventNotices.removeFirst()
    }

    func markLeaderboardRecorded() {
        session.markLeaderboardRecorded()
        state = session.state
        persist()
    }

    func newGame() {
        session = GameSession()
        state = session.state
        presentedError = nil
        pendingEventNotices.removeAll()
        eventPulse += 1
        persist()
    }

    @discardableResult
    private func perform(pulse: Bool = false, _ action: (inout GameSession) throws -> Void) -> Bool {
        let oldIDs = Set(session.state.notices.map(\.id))
        do {
            try action(&session)
            state = session.state
            presentedError = nil
            if pulse { eventPulse += 1 }

            let generated = session.state.notices
                .filter { !oldIDs.contains($0.id) }
                .reversed()
                .filter { notice in
                    notice.artworkName != nil || notice.kind == .market || notice.kind == .warning || notice.title == "本局结束"
                        || notice.title == "租房中介" || notice.title == "街头网吧"
                }
            pendingEventNotices.append(contentsOf: generated)
            persist()
            return true
        } catch {
            presentedError = error.localizedDescription
            return false
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
}
