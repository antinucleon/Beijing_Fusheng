import XCTest
import AVFoundation
@testable import BeijingFushengjiApp

final class GameEngineTests: XCTestCase {
    func testNewGameUsesOriginalStartingRules() {
        let session = GameSession(seed: 42)

        XCTAssertEqual(session.state.day, 0)
        XCTAssertEqual(session.state.cash, 2_000)
        XCTAssertEqual(session.state.debt, 5_500)
        XCTAssertEqual(session.state.bank, 0)
        XCTAssertEqual(session.state.health, 100)
        XCTAssertEqual(session.state.capacity, 100)
        XCTAssertTrue((5...8).contains(session.state.prices.count))
        XCTAssertEqual(session.state.locationID, -1)
    }

    func testBuyingUpdatesCashCapacityAndWeightedCost() throws {
        var state = GameState()
        state.cash = 20_000
        state.prices = [0: 200]
        state.holdings = [0: Holding(quantity: 2, averageCost: 100)]
        var session = GameSession(state: state, seed: 1)

        try session.buy(productID: 0, quantity: 3)

        XCTAssertEqual(session.state.cash, 19_400)
        XCTAssertEqual(session.state.holdings[0]?.quantity, 5)
        XCTAssertEqual(session.state.holdings[0]?.averageCost, 160)
        XCTAssertEqual(session.state.occupiedCapacity, 5)
    }

    func testSellingUsesCurrentMarketPrice() throws {
        var state = GameState()
        state.cash = 1_000
        state.prices = [6: 1_250]
        state.holdings = [6: Holding(quantity: 4, averageCost: 900)]
        var session = GameSession(state: state, seed: 1)

        try session.sell(productID: 6, quantity: 3)

        XCTAssertEqual(session.state.cash, 4_750)
        XCTAssertEqual(session.state.holdings[6]?.quantity, 1)
        XCTAssertEqual(session.state.holdings[6]?.averageCost, 900)
    }

    func testTravelAdvancesDayAndAppliesOriginalInterestRates() throws {
        var state = GameState()
        state.prices = [0: 200]
        state.debt = 10_000
        state.bank = 10_000
        var session = GameSession(state: state, seed: 8)

        try session.travel(to: 1)

        XCTAssertEqual(session.state.day, 1)
        XCTAssertEqual(session.state.locationID, 1)
        XCTAssertEqual(session.state.debt, 11_000)
        XCTAssertEqual(session.state.bank, 10_100)
        XCTAssertEqual(session.state.prices.count, 5)
    }

    func testFortiethDayLiquidatesAllInventory() throws {
        var state = GameState()
        state.day = 39
        state.cash = 500
        state.prices = [0: 200]
        state.holdings = [0: Holding(quantity: 3, averageCost: 100)]
        var session = GameSession(state: state, seed: 9)

        try session.travel(to: 1)

        XCTAssertTrue(session.state.isGameOver)
        XCTAssertTrue(session.state.holdings.isEmpty)
        XCTAssertGreaterThan(session.state.cash, 500)
        XCTAssertEqual(session.state.day, 40)
    }

    func testBankAndDebtTransactionsPreserveTotalValue() throws {
        var state = GameState()
        state.cash = 8_000
        state.bank = 2_000
        state.debt = 5_000
        state.prices = [0: 200]
        var session = GameSession(state: state, seed: 1)

        try session.deposit(1_000)
        XCTAssertEqual(session.state.cash, 7_000)
        XCTAssertEqual(session.state.bank, 3_000)
        XCTAssertEqual(session.state.notices.first?.artworkName, "bank-deposit")

        try session.withdraw(500)
        XCTAssertEqual(session.state.cash, 7_500)
        XCTAssertEqual(session.state.bank, 2_500)
        XCTAssertEqual(session.state.notices.first?.artworkName, "bank-withdraw")

        try session.repay(2_000)
        XCTAssertEqual(session.state.cash, 5_500)
        XCTAssertEqual(session.state.debt, 3_000)
        XCTAssertEqual(session.state.notices.first?.artworkName, "service-post-office")
    }

    func testInvalidTradeReportsSpecificError() {
        var state = GameState()
        state.cash = 10
        state.prices = [0: 200]
        var session = GameSession(state: state, seed: 1)

        XCTAssertThrowsError(try session.buy(productID: 0, quantity: 1)) { error in
            XCTAssertEqual(error as? GameActionError, .insufficientCash)
        }
    }

    func testOriginalAudioAndLegacyArtworkAreBundled() throws {
        let requiredSounds = ["buy", "money", "shutdoor", "opendoor", "hos", "death"]

        for sound in requiredSounds {
            let url = try XCTUnwrap(ResourceLocator.bundle.url(forResource: sound, withExtension: "wav", subdirectory: "Sounds"))
            let player = try AVAudioPlayer(contentsOf: url)
            XCTAssertGreaterThan(player.duration, 0, "\(sound).wav should contain playable PCM audio")
        }

        XCTAssertNotNil(ResourceLocator.bundle.url(forResource: "logo", withExtension: "png", subdirectory: "Legacy"))
        XCTAssertNotNil(ResourceLocator.bundle.url(forResource: "beijing-map", withExtension: "png", subdirectory: "Legacy"))

        for artwork in [
            "market-boom", "market-crash", "lucky-find", "street-danger", "money-loss",
            "service-bank", "service-hospital", "service-post-office", "service-agency", "service-internet-cafe",
            "post-office-poor", "post-office-roleModel", "post-office-donation", "post-office-marriage",
            "post-office-worship", "bank-deposit", "bank-withdraw",
            "hospital-healthy", "hospital-minor", "hospital-serious", "hospital-critical",
            "hospital-refused", "hospital-recovered",
            "agency-no-cash", "agency-maxed", "agency-success", "agency-cancelled",
            "internet-no-cash", "internet-limit", "internet-visit1", "internet-visit2", "internet-visit3"
        ] {
            XCTAssertNotNil(
                ResourceLocator.bundle.url(forResource: artwork, withExtension: "png", subdirectory: "Events"),
                "\(artwork).png should be bundled"
            )
        }
    }

    func testOlderNoticeWithoutGeneratedArtworkStillDecodes() throws {
        let data = Data(
            """
            {
              "id": "00000000-0000-0000-0000-000000000001",
              "day": 9,
              "kind": "warning",
              "title": "旧存档事件",
              "message": "这条消息来自插画功能之前。",
              "soundName": null
            }
            """.utf8
        )

        let notice = try JSONDecoder().decode(GameNotice.self, from: data)

        XCTAssertEqual(notice.day, 9)
        XCTAssertEqual(notice.title, "旧存档事件")
        XCTAssertNil(notice.artworkName)
    }

    func testSubwayDiagramMatchesTheOriginalOrthogonalTopology() throws {
        let positions = SubwayDiagram.positions
        let xizhimen = try XCTUnwrap(positions[2])
        let fuxingmen = try XCTUnwrap(positions[5])
        let changchunjie = try XCTUnwrap(positions[7])
        let jishuitan = try XCTUnwrap(positions[6])
        let chongwenmen = try XCTUnwrap(positions[3])
        let dongzhimen = try XCTUnwrap(positions[4])
        let jianguomen = try XCTUnwrap(positions[0])
        let beijingzhan = try XCTUnwrap(positions[1])

        XCTAssertEqual(xizhimen.x, fuxingmen.x)
        XCTAssertEqual(fuxingmen.x, changchunjie.x)
        XCTAssertEqual(jishuitan.x, chongwenmen.x, accuracy: 0.005)
        XCTAssertEqual(dongzhimen.x, jianguomen.x, accuracy: 0.005)
        XCTAssertEqual(jianguomen.x, beijingzhan.x, accuracy: 0.005)
        XCTAssertEqual(SubwayDiagram.line2Loop, [2, 6, 4, 0, 1, 3, 7, 5, 2])
        XCTAssertEqual(SubwayDiagram.line1, [9, 8, 5, 0])
        XCTAssertEqual(SubwayDiagram.line2Segments.map { [$0.0, $0.1] }, [
            [2, 6], [6, 4], [4, 0], [0, 1], [1, 3], [3, 7], [7, 5], [5, 2]
        ])
        XCTAssertEqual(SubwayDiagram.line1Segments.map { [$0.0, $0.1] }, [
            [9, 8], [8, 5], [5, 0]
        ])
    }

    func testAllOriginalRandomEventTablesWerePortedInSourceOrder() {
        XCTAssertEqual(OriginalEvents.market.count, 18)
        XCTAssertEqual(OriginalEvents.health.count, 12)
        XCTAssertEqual(OriginalEvents.property.count, 7)

        XCTAssertEqual(OriginalEvents.market.map(\.frequency), [
            170, 139, 100, 41, 37, 23, 37, 15, 40, 29, 35, 17, 24, 18, 160, 45, 35, 140
        ])
        XCTAssertEqual(OriginalEvents.health.map(\.damage), [3, 20, 1, 1, 1, 10, 5, 3, 1, 1, 1, 1])
        XCTAssertEqual(OriginalEvents.health.map(\.soundName), [
            "kill", "death", "dog", "harley", "hit", "flee", "death", "el", "vomit", "level", "lan", "breath"
        ])
        XCTAssertEqual(OriginalEvents.property.map(\.ratio), [10, 10, 40, 20, 15, 10, 5])
    }

    func testEveryOriginalMarketEventAppliesItsPriceGiftAndDebtEffect() {
        for (index, event) in OriginalEvents.market.enumerated() {
            var state = GameState()
            state.prices = [event.productID: 8_000]
            state.debt = 1_000
            var session = GameSession(state: state, seed: 1)

            XCTAssertTrue(session.applyMarketEvent(at: index), "event \(index)")

            let expectedPrice: Int
            if event.multiplier > 0 {
                expectedPrice = 8_000 * event.multiplier
            } else if event.divisor > 0 {
                expectedPrice = 8_000 / event.divisor
            } else {
                expectedPrice = 8_000
            }
            XCTAssertEqual(session.state.prices[event.productID], expectedPrice, "event \(index)")
            XCTAssertEqual(session.state.holdings[event.productID]?.quantity ?? 0, event.giftQuantity, "event \(index)")
            if event.giftQuantity > 0 {
                XCTAssertEqual(session.state.holdings[event.productID]?.averageCost, 0, "event \(index)")
            }
            XCTAssertEqual(session.state.debt, index == 17 ? 3_500 : 1_000, "event \(index)")
            let notice = session.state.notices.first(where: { $0.kind == .market })
            XCTAssertEqual(notice?.message, event.message)
            let expectedArtwork = index == 17 ? "money-loss"
                : event.giftQuantity > 0 ? "lucky-find"
                : event.divisor > 0 ? "market-crash"
                : "market-boom"
            XCTAssertEqual(notice?.artworkName, expectedArtwork, "event \(index)")
        }
    }

    func testMarketGiftRespectsHouseCapacityAndPreservesExistingAverageCost() {
        var state = GameState()
        state.capacity = 5
        state.prices = [0: 200]
        state.holdings = [0: Holding(quantity: 3, averageCost: 123)]
        var session = GameSession(state: state, seed: 1)

        XCTAssertTrue(session.applyMarketEvent(at: 15))
        XCTAssertEqual(session.state.holdings[0], Holding(quantity: 5, averageCost: 123))

        XCTAssertFalse(session.applyMarketEvent(at: 15))
        XCTAssertTrue(session.state.notices.contains(where: { $0.title == "出租屋已满" }))
    }

    func testPriceDropToZeroMakesProductUnavailableLikeOriginalSentinel() {
        var state = GameState()
        state.prices = [2: 5]
        var session = GameSession(state: state, seed: 1)

        session.applyMarketEvent(at: 13)

        XCTAssertNil(session.state.prices[2])
    }

    func testEveryOriginalHealthEventUsesExactDamageAndSound() {
        for (index, event) in OriginalEvents.health.enumerated() {
            var state = GameState()
            state.prices = [0: 100]
            state.health = 100
            var session = GameSession(state: state, seed: 1)

            session.applyHealthEvent(at: index)

            XCTAssertEqual(session.state.health, 100 - event.damage, "event \(index)")
            XCTAssertEqual(session.state.notices.first?.soundName, event.soundName, "event \(index)")
            XCTAssertEqual(session.state.notices.first?.artworkName, "street-danger", "event \(index)")
            XCTAssertTrue(session.state.notices.first?.message.contains("减少了\(event.damage)点") == true)
        }
    }

    func testEveryOriginalPropertyEventUsesTheSourcesIntegerPercentageFormula() {
        for (index, event) in OriginalEvents.property.enumerated() {
            var state = GameState()
            state.prices = [0: 100]
            state.cash = 12_345
            state.bank = 12_345
            var session = GameSession(state: state, seed: 1)

            session.applyPropertyEvent(at: index)

            let expected = (12_345 / 100) * (100 - event.ratio)
            if index == 4 || index == 5 {
                XCTAssertEqual(session.state.bank, expected, "event \(index)")
                XCTAssertEqual(session.state.cash, 12_345, "event \(index)")
            } else {
                XCTAssertEqual(session.state.cash, expected, "event \(index)")
                XCTAssertEqual(session.state.bank, 12_345, "event \(index)")
            }
            XCTAssertEqual(session.state.notices.first?.artworkName, "money-loss", "event \(index)")
        }
    }

    func testOriginalHackerOutcomesCanIncreaseOrDecreaseSavings() {
        var state = GameState()
        state.prices = [0: 100]
        state.bank = 120_000
        var session = GameSession(state: state, seed: 1)

        session.applyHackerEvent(bankChangeDivisor: 4, shouldDecrease: true)
        XCTAssertEqual(session.state.bank, 90_000)
        XCTAssertEqual(session.state.notices.first?.artworkName, "money-loss")

        session.applyHackerEvent(bankChangeDivisor: 3, shouldDecrease: false)
        XCTAssertEqual(session.state.bank, 120_000)
        XCTAssertEqual(session.state.notices.first?.artworkName, "lucky-find")
    }

    func testHospitalLetsPlayerChooseTreatmentBeforeCheckingCash() throws {
        var state = GameState()
        state.prices = [0: 100]
        state.health = 90
        state.cash = 35_000
        var session = GameSession(state: state, seed: 1)

        try session.heal(points: 10)
        XCTAssertEqual(session.state.health, 100)
        XCTAssertEqual(session.state.cash, 0)
        XCTAssertEqual(session.state.notices.first?.artworkName, "hospital-recovered")

        XCTAssertEqual(HospitalCondition(health: 100), .minor)
        XCTAssertEqual(HospitalCondition(health: 70), .minor)
        XCTAssertEqual(HospitalCondition(health: 69), .serious)
        XCTAssertEqual(HospitalCondition(health: 30), .serious)
        XCTAssertEqual(HospitalCondition(health: 29), .critical)

        var poorState = GameState()
        poorState.prices = [0: 100]
        poorState.health = 90
        poorState.cash = 34_999
        var poorSession = GameSession(state: poorState, seed: 1)
        XCTAssertThrowsError(try poorSession.heal(points: 10)) { error in
            XCTAssertEqual(error as? GameActionError, .hospitalRefusedForCash)
        }
        XCTAssertEqual(poorSession.state.health, 90)
        XCTAssertEqual(poorSession.state.cash, 34_999)
    }

    func testPostOfficeUsesCashForDebtAndOriginalDebtFreeWealthMessages() throws {
        var state = GameState()
        state.prices = [0: 100]
        state.cash = 2_000
        state.bank = 50_000
        state.debt = 5_000
        var session = GameSession(state: state, seed: 1)

        try session.repay(2_000)
        XCTAssertEqual(session.state.cash, 0)
        XCTAssertEqual(session.state.bank, 50_000)
        XCTAssertEqual(session.state.debt, 3_000)

        let cases: [(Int, PostOfficeReply, String)] = [
            (999, .poor, "你没钱"),
            (1_000, .roleModel, "年轻人的典范"),
            (1_001, .donation, "支援家乡1000元"),
            (100_000, .roleModel, "年轻人的典范"),
            (100_001, .marriage, "把我女儿嫁给您"),
            (10_000_000, .roleModel, "年轻人的典范"),
            (10_000_001, .worship, "您简直是我亲爹")
        ]
        for (wealth, expectedReply, phrase) in cases {
            var debtFree = GameState()
            debtFree.prices = [0: 100]
            debtFree.cash = wealth
            debtFree.debt = 0
            let debtFreeSession = GameSession(state: debtFree, seed: 1)
            XCTAssertEqual(debtFreeSession.postOfficeReplyWhenDebtFree(), expectedReply, "wealth \(wealth)")
            XCTAssertTrue(debtFreeSession.postOfficeMessageWhenDebtFree()?.contains(phrase) == true, "wealth \(wealth)")
        }
    }

    func testHouseAgencyUsesBothOriginalCashFormulasAndStopsAt140() throws {
        var exactMinimum = GameState()
        exactMinimum.prices = [0: 100]
        exactMinimum.cash = 30_000
        var minimumSession = GameSession(state: exactMinimum, seed: 1)
        XCTAssertTrue(try minimumSession.houseAgencyOfferMessage().contains("花费20000元"))
        try minimumSession.rentLargerHouse()
        XCTAssertEqual(minimumSession.state.cash, 5_000)
        XCTAssertEqual(minimumSession.state.capacity, 110)
        XCTAssertEqual(minimumSession.state.notices.first?.artworkName, "agency-success")

        var richer = GameState()
        richer.prices = [0: 100]
        richer.cash = 40_000
        var richerSession = GameSession(state: richer, seed: 1)
        XCTAssertTrue(try richerSession.houseAgencyOfferMessage().contains("花费20000元"))
        try richerSession.rentLargerHouse()
        XCTAssertEqual(richerSession.state.cash, 18_000)
        XCTAssertEqual(richerSession.state.capacity, 110)

        var maxed = GameState()
        maxed.prices = [0: 100]
        maxed.cash = 1_000_000
        maxed.capacity = 140
        let maxedSession = GameSession(state: maxed, seed: 1)
        XCTAssertThrowsError(try maxedSession.houseAgencyOfferMessage()) { error in
            XCTAssertEqual(error as? GameActionError, .agencyHouseMaxed)
        }
    }

    func testInternetCafeRequires15CashPaysOneToTenAndAllowsOnlyThreeVisits() throws {
        var state = GameState()
        state.prices = [0: 100]
        state.cash = 15
        var session = GameSession(state: state, seed: 7)

        for visit in 1...3 {
            let before = session.state.cash
            try session.visitInternetCafe()
            XCTAssertEqual(session.state.internetCafeVisitCount, visit)
            XCTAssertTrue((1...10).contains(session.state.cash - before))
            XCTAssertEqual(session.state.notices.first?.artworkName, "internet-visit\(visit)")
        }
        XCTAssertThrowsError(try session.visitInternetCafe()) { error in
            XCTAssertEqual(error as? GameActionError, .internetCafeLimit)
        }

        var poor = GameState()
        poor.prices = [0: 100]
        poor.cash = 14
        let poorSession = GameSession(state: poor, seed: 1)
        XCTAssertThrowsError(try poorSession.validateInternetCafeEntry()) { error in
            XCTAssertEqual(error as? GameActionError, .internetCafeNeedsCash)
        }
    }

    func testRestrictedGoodsReduceFameEverySaleButWarnOnlyOnce() throws {
        var state = GameState()
        state.prices = [4: 8_000]
        state.holdings = [4: Holding(quantity: 2, averageCost: 5_000)]
        var session = GameSession(state: state, seed: 1)

        try session.sell(productID: 4, quantity: 1)
        try session.sell(productID: 4, quantity: 1)

        XCTAssertEqual(session.state.reputation, 86)
        XCTAssertEqual(session.state.notices.filter { $0.title == "名声下降" }.count, 1)
    }

    @MainActor
    func testOriginalTopTenLeaderboardIsSeededAndRanked() {
        let defaults = isolatedLeaderboardDefaults()
        defer { defaults.removePersistentDomain(forName: defaultsSuiteName) }
        let leaderboard = LeaderboardStore(defaults: defaults, saveKey: "scores")

        XCTAssertEqual(leaderboard.entries.count, 10)
        XCTAssertEqual(leaderboard.entries.first?.name, "赖皮张")
        XCTAssertEqual(leaderboard.entries.first?.score, 12_500_720)
        XCTAssertEqual(leaderboard.entries.last?.score, 3)
        XCTAssertEqual(leaderboard.qualifyingRank(for: 12_500_720), 1)
        XCTAssertEqual(leaderboard.qualifyingRank(for: 2), nil)
        XCTAssertEqual(leaderboard.qualifyingRank(for: 0), nil)
    }

    @MainActor
    func testEqualLeaderboardScoreInsertsBeforeOldEntryAndPersists() {
        let defaults = isolatedLeaderboardDefaults()
        defer { defaults.removePersistentDomain(forName: defaultsSuiteName) }
        let leaderboard = LeaderboardStore(defaults: defaults, saveKey: "scores")

        XCTAssertEqual(leaderboard.qualifyingRank(for: 34_900), 5)
        let inserted = leaderboard.insert(name: "  铁牛  ", score: 34_900, health: 88, reputation: 15)

        XCTAssertEqual(inserted?.name, "铁牛")
        XCTAssertEqual(leaderboard.entries[4].name, "铁牛")
        XCTAssertEqual(leaderboard.entries[4].health, 88)
        XCTAssertEqual(leaderboard.entries[4].reputationTitle, "很差")
        XCTAssertEqual(leaderboard.entries.count, 10)

        let reloaded = LeaderboardStore(defaults: defaults, saveKey: "scores")
        XCTAssertEqual(reloaded.entries[4].name, "铁牛")
        XCTAssertEqual(reloaded.entries[4].score, 34_900)
    }

    @MainActor
    func testOriginalReputationTitlesCoverEveryRange() {
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 100), "德高望重")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 95), "杰出青年")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 85), "一般般")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 70), "不佳")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 50), "争议人物")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 30), "差")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 15), "很差")
        XCTAssertEqual(LeaderboardStore.reputationTitle(for: 5), "江湖唾弃")
    }

    private var defaultsSuiteName: String { "BeijingFushengjiTests.Leaderboard" }

    private func isolatedLeaderboardDefaults() -> UserDefaults {
        let defaults = UserDefaults(suiteName: defaultsSuiteName)!
        defaults.removePersistentDomain(forName: defaultsSuiteName)
        return defaults
    }
}
