import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var audio: AudioManager
    @EnvironmentObject private var leaderboard: LeaderboardStore

    @State private var selectedProductID: Int?
    @State private var tradeRequest: RetroTradeRequest?
    @State private var showsBank = false
    @State private var showsHospital = false
    @State private var showsPostOffice = false
    @State private var postOfficeReply: PostOfficeReply?
    @State private var serviceReply: ServiceReply?
    @State private var showsAgency = false
    @State private var showsInternetCafe = false
    @State private var agencyOffer = ""
    @State private var showsNewGameConfirmation = false
    @State private var showsBossScreen = false
    @State private var serviceMessage: String?
    @State private var showsLeaderboard = false
    @State private var leaderboardCandidate: LeaderboardCandidate?
    @State private var completedLeaderboardEntry = false

    private var selectedProduct: Product? {
        guard let selectedProductID else { return nil }
        return Product.catalog.first(where: { $0.id == selectedProductID })
    }

    private var selectedHolding: Holding? {
        guard let selectedProductID else { return nil }
        return store.state.holdings[selectedProductID]
    }

    private var selectedPrice: Int? {
        guard let selectedProductID else { return nil }
        return store.state.prices[selectedProductID]
    }

    var body: some View {
        ZStack {
            MetalCityView(pulse: store.eventPulse)
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color(red: 0.015, green: 0.025, blue: 0.040).opacity(0.34),
                    Color(red: 0.018, green: 0.040, blue: 0.055).opacity(0.78)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
                .ignoresSafeArea()

            VStack(spacing: 14) {
                retroHeader

                HStack(spacing: 14) {
                    RetroMarketTable(selection: $selectedProductID)
                    tradeConsole
                    RetroInventoryTable(selection: $selectedProductID)
                }
                .frame(minHeight: 260, idealHeight: 285, maxHeight: 330)

                HStack(spacing: 14) {
                    RetroStatusConsole()
                        .frame(width: 370)
                    RetroSubwayBoard(showsBossScreen: $showsBossScreen)
                }
                .frame(minHeight: 235, maxHeight: .infinity)

                serviceBar
                RetroTicker()
                    .frame(height: 32)
            }
            .padding(.horizontal, 22)
            .padding(.top, 16)
            .padding(.bottom, 18)

            if store.state.isGameOver {
                RetroGameOverOverlay()
            }

            if showsBossScreen {
                BossScreen(isPresented: $showsBossScreen)
                    .transition(.opacity)
                    .zIndex(10)
            }

            if let notice = store.pendingEventNotices.first {
                RetroEventOverlay(notice: notice) {
                    store.dismissPendingEvent()
                }
                .zIndex(20)
            }
        }
        .frame(minWidth: 1120, minHeight: 720)
        .environment(\.colorScheme, .dark)
        .onAppear {
            repairSelection()
            reviewFinishedGame()
        }
        .onChange(of: store.state.prices) { _, _ in repairSelection() }
        .onChange(of: store.state.notices.first?.id) { _, _ in
            if let notice = store.state.notices.first {
                if notice.kind != .market, notice.kind != .warning, notice.title != "本局结束" {
                    audio.play(for: notice)
                }
            }
        }
        .onChange(of: store.presentedError) { _, value in
            if value != nil { audio.play(.miss) }
        }
        .onChange(of: store.state.isGameOver) { _, isGameOver in
            if isGameOver { reviewFinishedGame() }
        }
        .sheet(item: $tradeRequest) { request in
            RetroTradeDialog(request: request)
                .environmentObject(store)
        }
        .sheet(isPresented: $showsBank) {
            RetroBankDialog()
                .environmentObject(store)
        }
        .sheet(isPresented: $showsHospital) {
            RetroHospitalDialog()
                .environmentObject(store)
        }
        .sheet(isPresented: $showsPostOffice) {
            RetroPostOfficeDialog()
                .environmentObject(store)
        }
        .sheet(item: $postOfficeReply) { reply in
            RetroPostOfficeReplyDialog(reply: reply)
                .environmentObject(store)
        }
        .sheet(item: $serviceReply) { reply in
            ServiceReplyDialog(reply: reply)
        }
        .sheet(isPresented: $showsAgency) {
            RetroAgencyDialog(offer: agencyOffer)
                .environmentObject(store)
        }
        .sheet(isPresented: $showsInternetCafe) {
            RetroInternetCafeDialog()
                .environmentObject(store)
                .interactiveDismissDisabled()
        }
        .sheet(isPresented: $showsLeaderboard) {
            LeaderboardView()
                .environmentObject(leaderboard)
        }
        .sheet(item: $leaderboardCandidate, onDismiss: {
            if completedLeaderboardEntry {
                completedLeaderboardEntry = false
                showsLeaderboard = true
            }
        }) { candidate in
            LeaderboardEntryView(candidate: candidate) {
                completedLeaderboardEntry = true
            }
            .environmentObject(store)
            .environmentObject(leaderboard)
            .interactiveDismissDisabled()
        }
        .alert("无法完成", isPresented: errorBinding) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(store.presentedError ?? "发生了未知错误。")
        }
        .alert("提示", isPresented: serviceBinding) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(serviceMessage ?? "")
        }
        .alert("开始新游戏？", isPresented: $showsNewGameConfirmation) {
            Button("取消", role: .cancel) {}
            Button("重新开始", role: .destructive) {
                store.newGame()
                audio.play(.level)
                repairSelection()
            }
        } message: {
            Text("当前进度将被覆盖。")
        }
    }

    private var retroHeader: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.28), Color.cyan.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "tram.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
            }
            .frame(width: 48, height: 48)
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppTheme.accent.opacity(0.24), lineWidth: 1)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("北京浮生记")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("BEIJING FUSHENGJI · \(store.state.currentLocation.name)")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            MetalBadge()

            Spacer()

            VStack(alignment: .trailing, spacing: 5) {
                HStack(spacing: 7) {
                    Text("DAY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(String(format: "%02d", store.state.day))
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.accent)
                        .monospacedDigit()
                    Text("/ 40")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                ProgressView(value: Double(store.state.day), total: 40)
                    .progressViewStyle(.linear)
                    .tint(AppTheme.accent)
                    .frame(width: 125)
            }

            VStack(alignment: .trailing, spacing: 5) {
                HStack(spacing: 8) {
                    Button {
                        audio.isMuted.toggle()
                        if !audio.isMuted { audio.play(.openDoor) }
                    } label: {
                        Image(systemName: audio.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .frame(width: 18)
                    }
                    .buttonStyle(ModernIconButtonStyle(isActive: !audio.isMuted))
                    Text(audio.isMuted ? "音效已关闭" : "原版音效")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Slider(value: $audio.volume, in: 0...1)
                    .tint(AppTheme.accent)
                    .frame(width: 125)
                    .disabled(audio.isMuted)
            }

            Button {
                showsLeaderboard = true
            } label: {
                Image(systemName: "trophy.fill")
                    .frame(width: 18)
            }
            .buttonStyle(ModernIconButtonStyle(isActive: true))
            .help("北京浮生高手榜")

            Button {
                showsNewGameConfirmation = true
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .frame(width: 18)
            }
            .buttonStyle(ModernIconButtonStyle())
            .help("开始新游戏")
        }
        .padding(.horizontal, 16)
        .frame(height: 66)
        .background(Color(red: 0.040, green: 0.060, blue: 0.080).opacity(0.94), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.07), lineWidth: 1)
        }
    }

    private var tradeConsole: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 4)
            Text("买 进")
                .font(.system(size: 16, weight: .bold, design: .serif))

            Button("买进  ==> ") {
                beginBuy()
            }
            .buttonStyle(RetroButtonStyle(accent: true))
            .disabled(!canBuy)

            Image(systemName: "arrow.right.arrow.left")
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(AppTheme.textSecondary)
                .frame(height: 42)

            Text("卖 出")
                .font(.system(size: 16, weight: .bold, design: .serif))

            Button(" <==  卖出") {
                beginSell()
            }
            .buttonStyle(RetroButtonStyle())
            .disabled(!canSell)

            if let selectedProduct {
                Text(selectedProduct.shortName)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
            } else {
                Text("请选择商品")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
        }
        .padding(8)
        .frame(width: 138)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.065), lineWidth: 1)
        }
    }

    private var serviceBar: some View {
        HStack(spacing: 12) {
            RetroServiceButton(title: "银  行", symbol: "building.columns") {
                audio.play(.openDoor)
                showsBank = true
            }
            RetroServiceButton(title: "医  院", symbol: "cross.case") {
                audio.play(.openDoor)
                if store.state.health >= 100 {
                    serviceReply = .hospitalHealthy
                } else {
                    showsHospital = true
                }
            }
            RetroServiceButton(title: "邮  局", symbol: "envelope") {
                audio.play(.openDoor)
                if let reply = store.postOfficeReplyWhenDebtFree() {
                    postOfficeReply = reply
                } else {
                    showsPostOffice = true
                }
            }
            RetroServiceButton(title: "租房中介", symbol: "house") {
                if store.state.capacity >= 140 {
                    serviceReply = .agencyMaxed
                } else if store.state.cash < 30_000 {
                    serviceReply = .agencyNoCash
                } else if let offer = store.houseAgencyOfferMessage() {
                    agencyOffer = offer
                    showsAgency = true
                }
            }
            RetroServiceButton(title: "网  吧", symbol: "desktopcomputer") {
                if store.state.internetCafeVisitCount >= 3 {
                    serviceReply = .internetLimit
                } else if store.state.cash < 15 {
                    serviceReply = .internetNoCash
                } else {
                    showsInternetCafe = true
                }
            }
            RetroServiceButton(title: "高手榜", symbol: "trophy") {
                showsLeaderboard = true
            }
            Spacer()
            Button("老板来了") {
                audio.play(.shutDoor)
                withAnimation(.easeOut(duration: 0.12)) { showsBossScreen = true }
            }
            .buttonStyle(RetroButtonStyle(danger: true))
            .help("立即用工作报表遮住游戏")
        }
        .padding(.horizontal, 12)
        .frame(height: 54)
        .background(Color(red: 0.040, green: 0.060, blue: 0.080).opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        }
    }

    private var canBuy: Bool {
        selectedPrice != nil && !store.state.isGameOver
    }

    private var canSell: Bool {
        selectedHolding != nil && !store.state.isGameOver
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.presentedError != nil },
            set: { if !$0 { store.presentedError = nil } }
        )
    }

    private var serviceBinding: Binding<Bool> {
        Binding(
            get: { serviceMessage != nil },
            set: { if !$0 { serviceMessage = nil } }
        )
    }

    private func repairSelection() {
        if let selectedProductID,
           store.state.prices[selectedProductID] != nil || store.state.holdings[selectedProductID] != nil {
            return
        }
        self.selectedProductID = store.state.prices.keys.sorted().first
    }

    private func beginBuy() {
        guard let id = selectedProductID,
              let product = Product.catalog.first(where: { $0.id == id }),
              let price = store.state.prices[id] else {
            serviceMessage = "我还没有选定买什么物品呢。"
            return
        }
        guard store.state.cash >= price else {
            serviceMessage = store.state.bank > 0
                ? "俺带的现金不够，去银行提点钱吧。"
                : "俺的现金不够，银行又没有存款，咋办哩？"
            return
        }
        let maximum = min(store.state.cash / price, store.state.availableCapacity)
        tradeRequest = RetroTradeRequest(mode: .buy, product: product, maximum: maximum, price: price, cash: store.state.cash)
    }

    private func beginSell() {
        guard let id = selectedProductID,
              let product = Product.catalog.first(where: { $0.id == id }),
              let holding = store.state.holdings[id] else {
            return
        }
        guard let price = store.state.prices[id] else {
            serviceMessage = "哦？仿佛没有人在这里做\(product.name)生意。"
            return
        }
        tradeRequest = RetroTradeRequest(mode: .sell, product: product, maximum: holding.quantity, price: price, cash: store.state.cash)
    }

    private func reviewFinishedGame() {
        guard store.state.isGameOver, !store.state.hasRecordedLeaderboardResult else { return }
        let score = store.state.cash + store.state.bank - store.state.debt
        if let candidate = leaderboard.makeCandidate(
            score: score,
            health: store.state.health,
            reputation: store.state.reputation
        ) {
            leaderboardCandidate = candidate
        } else {
            store.markLeaderboardRecorded()
            if score > 0 { showsLeaderboard = true }
        }
    }
}

private struct RetroMarketTable: View {
    @EnvironmentObject private var store: GameStore
    @Binding var selection: Int?

    private var products: [Product] {
        Product.catalog.filter { store.state.prices[$0.id] != nil }
    }

    var body: some View {
        RetroGroupBox(title: "黑  市") {
            VStack(spacing: 0) {
                RetroTableHeader(columns: [("商品", .infinity), ("黑市价格", 112)])
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(products) { product in
                            let isSelected = selection == product.id
                            Button {
                                selection = product.id
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "dollarsign.circle.fill")
                                        .foregroundStyle(isSelected ? AppTheme.accent : AppTheme.gold)
                                    Text(product.name)
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text((store.state.prices[product.id] ?? 0).yuan)
                                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                                        .frame(width: 112, alignment: .trailing)
                                }
                                .font(.system(size: 12))
                                .padding(.horizontal, 8)
                                .frame(height: 31)
                                .foregroundStyle(.white)
                                .background(isSelected ? AppTheme.accent.opacity(0.14) : Color.white.opacity(0.025))
                                .overlay(alignment: .bottom) { Divider().overlay(Color.white.opacity(0.045)) }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .retroTableBorder()
        }
    }
}

private struct RetroInventoryTable: View {
    @EnvironmentObject private var store: GameStore
    @Binding var selection: Int?

    private var products: [Product] {
        Product.catalog.filter { store.state.holdings[$0.id] != nil }
    }

    var body: some View {
        RetroGroupBox(title: "您的出租屋") {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text("商品").frame(maxWidth: .infinity, alignment: .leading)
                    Text("买进价格").frame(width: 94, alignment: .trailing)
                    Text("数量").frame(width: 58, alignment: .trailing)
                }
                .retroTableHeader()

                if products.isEmpty {
                    VStack(spacing: 9) {
                        Image(systemName: "shippingbox")
                            .font(.title2)
                            .foregroundStyle(AppTheme.textSecondary)
                        Text("出租屋里还没有货物")
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white.opacity(0.018))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(products) { product in
                                let holding = store.state.holdings[product.id]!
                                let isSelected = selection == product.id
                                Button {
                                    selection = product.id
                                } label: {
                                    HStack(spacing: 0) {
                                        Text(product.name)
                                            .lineLimit(1)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Text(holding.averageCost.yuan)
                                            .frame(width: 94, alignment: .trailing)
                                        Text("\(holding.quantity)")
                                            .frame(width: 58, alignment: .trailing)
                                    }
                                    .font(.system(size: 12, design: .monospaced))
                                    .padding(.horizontal, 8)
                                    .frame(height: 31)
                                    .foregroundStyle(.white)
                                    .background(isSelected ? AppTheme.accent.opacity(0.14) : Color.white.opacity(0.025))
                                    .overlay(alignment: .bottom) { Divider().overlay(Color.white.opacity(0.045)) }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .retroTableBorder()
        }
    }
}

private struct RetroStatusConsole: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        RetroGroupBox(title: "您的状态") {
            VStack(spacing: 8) {
                LEDRow(label: "现  金", value: store.state.cash, color: .green)
                LEDRow(label: "存  款", value: store.state.bank, color: .green)
                LEDRow(label: "欠  债", value: store.state.debt, color: .red)
                HStack(spacing: 10) {
                    LEDCompact(label: "健康", value: store.state.health, color: store.state.health < 30 ? .red : .green)
                    LEDCompact(label: "名声", value: store.state.reputation, color: .green)
                }
                HStack {
                    Text("容量  \(store.state.occupiedCapacity) / \(store.state.capacity)")
                    Spacer()
                    Text("净资产  \(store.state.netWorth.yuan)")
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}

private struct LEDRow: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundStyle(AppTheme.textSecondary)
                .frame(width: 54, alignment: .leading)
            LEDDisplay(text: String(value), color: color)
        }
    }
}

private struct LEDCompact: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AppTheme.textSecondary)
            LEDDisplay(text: String(value), color: color)
        }
    }
}

private struct LEDDisplay: View {
    let text: String
    let color: Color

    var body: some View {
        ZStack(alignment: .trailing) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.48))
            Text(text)
                .font(.system(size: 25, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.35), radius: 3)
                .padding(.horizontal, 8)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(height: 35)
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.white.opacity(0.055), lineWidth: 1)
        }
    }
}

private struct RetroSubwayBoard: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var audio: AudioManager
    @Binding var showsBossScreen: Bool

    private let line1Color = Color(red: 0.98, green: 0.34, blue: 0.30)
    private let line2Color = Color(red: 0.30, green: 0.58, blue: 1.00)

    var body: some View {
        RetroGroupBox(title: "北京地铁 · 选择下一站") {
            GeometryReader { geometry in
                ZStack {
                    Color(red: 0.025, green: 0.045, blue: 0.062)

                    Canvas { context, size in
                        drawGrid(context: &context, size: size)
                        drawRoutes(context: &context, size: size)
                    }

                    ForEach(Location.all) { location in
                        if let position = SubwayDiagram.positions[location.id] {
                            ModernMetroStation(
                                location: location,
                                isCurrent: store.state.locationID == location.id,
                                isTransfer: location.id == 5 || location.id == 0,
                                labelBelow: location.id == 2 || location.id == 6 || location.id == 4
                            ) {
                                audio.play(.shutDoor)
                                store.travel(to: location.id)
                            }
                            .disabled(store.state.locationID == location.id || store.state.isGameOver)
                            .position(x: geometry.size.width * position.x, y: geometry.size.height * position.y)
                        }
                    }

                    HStack(spacing: 12) {
                        MetroLineLegend(number: "1", name: "1号线", color: line1Color)
                        MetroLineLegend(number: "2", name: "2号线", color: line2Color)
                    }
                    .padding(.leading, 14)
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .background(Color(red: 0.025, green: 0.045, blue: 0.062))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                }
            }
        }
    }

    private func drawRoutes(context: inout GraphicsContext, size: CGSize) {
        func point(_ id: Int) -> CGPoint {
            let normalized = SubwayDiagram.positions[id] ?? SubwayDiagram.Point(x: 0, y: 0)
            return CGPoint(x: size.width * normalized.x, y: size.height * normalized.y)
        }

        for segment in SubwayDiagram.line2Segments {
            drawRouteSegment(context: &context, from: point(segment.0), to: point(segment.1), color: line2Color)
        }

        for segment in SubwayDiagram.line1Segments {
            drawRouteSegment(context: &context, from: point(segment.0), to: point(segment.1), color: line1Color)
        }
    }

    private func drawRouteSegment(
        context: inout GraphicsContext,
        from start: CGPoint,
        to end: CGPoint,
        color: Color
    ) {
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        context.stroke(
            path,
            with: .color(.black.opacity(0.58)),
            style: StrokeStyle(lineWidth: 13, lineCap: .round, lineJoin: .round)
        )
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round)
        )
    }

    private func drawGrid(context: inout GraphicsContext, size: CGSize) {
        var grid = Path()
        let step: CGFloat = 32
        var x: CGFloat = 0
        while x <= size.width {
            grid.move(to: CGPoint(x: x, y: 0))
            grid.addLine(to: CGPoint(x: x, y: size.height))
            x += step
        }
        var y: CGFloat = 0
        while y <= size.height {
            grid.move(to: CGPoint(x: 0, y: y))
            grid.addLine(to: CGPoint(x: size.width, y: y))
            y += step
        }
        context.stroke(grid, with: .color(.white.opacity(0.022)), lineWidth: 1)
    }
}

private struct ModernMetroStation: View {
    let location: Location
    let isCurrent: Bool
    let isTransfer: Bool
    let labelBelow: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                stationMarker
                Text(location.name)
                    .font(.system(size: 11, weight: isCurrent ? .bold : .semibold, design: .rounded))
                    .foregroundStyle(isCurrent ? AppTheme.accent : Color.white.opacity(0.88))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color(red: 0.025, green: 0.045, blue: 0.062).opacity(0.94), in: Capsule())
                    .offset(y: labelBelow ? 23 : -23)
            }
            .frame(width: 96, height: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(location.name)
        .help(isCurrent ? "当前站 · \(location.name)" : "前往 \(location.name)（推进一天）")
    }

    private var stationMarker: some View {
        ZStack {
            Circle()
                .fill(isCurrent ? AppTheme.accent : Color.white)
                .frame(width: isTransfer ? 24 : 18, height: isTransfer ? 24 : 18)
                .shadow(color: isCurrent ? AppTheme.accent.opacity(0.55) : .black.opacity(0.42), radius: isCurrent ? 8 : 3)
            Circle()
                .fill(Color(red: 0.025, green: 0.045, blue: 0.062))
                .frame(width: isTransfer ? 14 : 9, height: isTransfer ? 14 : 9)
            if isTransfer {
                Circle()
                    .stroke(isCurrent ? AppTheme.accent : Color.white, lineWidth: 2)
                    .frame(width: 8, height: 8)
            }
        }
    }
}

private struct MetroLineLegend: View {
    let number: String
    let name: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text(number)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 18, height: 18)
                .background(color, in: Circle())
            Text(name)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Color.black.opacity(0.28), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.05), lineWidth: 1))
    }
}

private struct RetroTicker: View {
    @EnvironmentObject private var store: GameStore

    private var message: String {
        guard let notice = store.state.notices.first else { return "欢迎来到北京。" }
        return "第\(notice.day)天  \(notice.title)：\(notice.message)"
    }

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppTheme.accent)
                .frame(width: 7, height: 7)
                .shadow(color: AppTheme.accent.opacity(0.6), radius: 4)
            Text(message)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.78))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 13)
        .background(Color.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        }
    }
}

private struct RetroGroupBox<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(0.7)
                .foregroundStyle(.white.opacity(0.84))
                .frame(maxWidth: .infinity, alignment: .leading)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(12)
        .background(Color(red: 0.040, green: 0.060, blue: 0.080).opacity(0.94), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.065), lineWidth: 1)
        }
    }
}

private struct RetroTableHeader: View {
    let columns: [(String, CGFloat)]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(columns.enumerated()), id: \.offset) { _, column in
                if column.1.isInfinite {
                    Text(column.0).frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text(column.0).frame(width: column.1, alignment: .trailing)
                }
            }
        }
        .retroTableHeader()
    }
}

private struct RetroServiceButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .frame(minWidth: 96)
        }
        .buttonStyle(RetroButtonStyle())
    }
}

private struct RetroButtonStyle: ButtonStyle {
    var accent = false
    var danger = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(danger ? Color.white : (accent ? Color.black.opacity(0.82) : Color.white.opacity(configuration.isPressed ? 0.62 : 0.86)))
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(buttonColor(configuration: configuration))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(danger ? Color.red.opacity(0.35) : Color.white.opacity(0.07), lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }

    private func buttonColor(configuration: Configuration) -> Color {
        if danger { return Color(red: 0.66, green: 0.18, blue: 0.17).opacity(configuration.isPressed ? 0.72 : 0.94) }
        if accent { return AppTheme.accent.opacity(configuration.isPressed ? 0.72 : 0.94) }
        return Color.white.opacity(configuration.isPressed ? 0.10 : 0.055)
    }
}

private struct ModernIconButtonStyle: ButtonStyle {
    var isActive = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(isActive ? AppTheme.accent : Color.white.opacity(0.76))
            .frame(width: 36, height: 36)
            .background(
                isActive ? AppTheme.accent.opacity(0.10) : Color.white.opacity(configuration.isPressed ? 0.10 : 0.05),
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isActive ? AppTheme.accent.opacity(0.20) : Color.white.opacity(0.07), lineWidth: 1)
            }
    }
}

private struct RetroTinyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .bold))
            .frame(width: 24, height: 24)
            .foregroundStyle(.white.opacity(0.78))
            .background(Color.white.opacity(configuration.isPressed ? 0.12 : 0.05), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

private struct BossScreen: View {
    @EnvironmentObject private var audio: AudioManager
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color(red: 0.93, green: 0.94, blue: 0.90)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "tablecells")
                        .foregroundStyle(.green)
                    Text("2026 年度销售数据汇总.xlsx")
                        .font(.headline)
                    Spacer()
                    Button("返回工作") {
                        audio.play(.openDoor)
                        isPresented = false
                    }
                    .keyboardShortcut(.escape, modifiers: [])
                }
                .padding(12)
                .background(Color(red: 0.12, green: 0.42, blue: 0.24))
                .foregroundStyle(.white)

                Text("华北区第三季度销售报表")
                    .font(.system(size: 22, weight: .bold))
                    .padding(18)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 8), spacing: 0) {
                    ForEach(0..<96, id: \.self) { index in
                        Text(index < 8 ? ["部门", "一月", "二月", "三月", "季度", "预算", "完成率", "备注"][index] : index % 8 == 0 ? "第\(index / 8)组" : "\(82 + (index * 17) % 911)")
                            .font(.system(size: 11, design: .monospaced))
                            .frame(maxWidth: .infinity, minHeight: 29)
                            .background(index < 8 ? Color.green.opacity(0.18) : .white)
                            .overlay(Rectangle().stroke(Color.gray.opacity(0.45), lineWidth: 0.5))
                    }
                }
                .padding(.horizontal, 18)
                Spacer()
            }
        }
    }
}

private struct RetroGameOverOverlay: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var audio: AudioManager

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("北京浮生记")
                    .font(.system(size: 24, weight: .bold, design: .serif))
                Text("四十天结束")
                    .font(.headline)
                LEDDisplay(text: String(store.state.netWorth), color: store.state.netWorth >= 0 ? .green : .red)
                    .frame(width: 280)
                Text("最终净资产")
                Button("再来一局") {
                    store.newGame()
                    audio.play(.level)
                }
                .buttonStyle(RetroButtonStyle(accent: true))
            }
            .padding(28)
            .foregroundStyle(.white)
            .background(Color(red: 0.040, green: 0.060, blue: 0.080), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            }
            .shadow(radius: 30)
        }
    }
}

private struct LeaderboardView: View {
    @EnvironmentObject private var leaderboard: LeaderboardStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppTheme.gold.opacity(0.13))
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppTheme.gold)
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 3) {
                    Text("北京浮生高手榜")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    Text("BEIJING WEALTH TOP 10")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                Button("完成") { dismiss() }
                    .buttonStyle(RetroButtonStyle())
                    .keyboardShortcut(.defaultAction)
            }
            .padding(22)

            leaderboardHeader

            ScrollView {
                LazyVStack(spacing: 7) {
                    ForEach(Array(leaderboard.entries.enumerated()), id: \.element.id) { index, entry in
                        LeaderboardRow(rank: index + 1, entry: entry)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
            }
        }
        .foregroundStyle(.white)
        .background(Color(red: 0.025, green: 0.040, blue: 0.056))
        .frame(width: 780, height: 650)
        .presentationBackground(Color(red: 0.025, green: 0.040, blue: 0.056))
    }

    private var leaderboardHeader: some View {
        HStack(spacing: 12) {
            Text("名次").frame(width: 72, alignment: .leading)
            Text("姓名").frame(maxWidth: .infinity, alignment: .leading)
            Text("金钱").frame(width: 145, alignment: .trailing)
            Text("健康程度").frame(width: 90, alignment: .trailing)
            Text("名声").frame(width: 100, alignment: .trailing)
        }
        .font(.system(size: 10, weight: .bold, design: .rounded))
        .foregroundStyle(AppTheme.textSecondary)
        .padding(.horizontal, 30)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.025))
    }
}

private struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry

    private var rankColor: Color {
        switch rank {
        case 1: AppTheme.gold
        case 2: Color(red: 0.76, green: 0.82, blue: 0.88)
        case 3: Color(red: 0.80, green: 0.50, blue: 0.28)
        default: AppTheme.textSecondary
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 7) {
                Image(systemName: rank <= 3 ? "medal.fill" : "number")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(rankColor)
                Text(String(format: "%02d", rank))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(rankColor)
            }
            .frame(width: 72, alignment: .leading)

            Text(entry.name)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(entry.score.yuan)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(rank <= 3 ? AppTheme.gold : .white.opacity(0.82))
                .frame(width: 145, alignment: .trailing)

            Label("\(entry.health)", systemImage: "heart.fill")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(entry.health < 30 ? AppTheme.warning : Color.pink.opacity(0.84))
                .frame(width: 90, alignment: .trailing)

            Text(entry.reputationTitle)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.68))
                .frame(width: 100, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(
            rank <= 3 ? rankColor.opacity(0.055) : Color.white.opacity(0.022),
            in: RoundedRectangle(cornerRadius: 11, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(rank <= 3 ? rankColor.opacity(0.12) : Color.white.opacity(0.035), lineWidth: 1)
        }
    }
}

private struct LeaderboardEntryView: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var leaderboard: LeaderboardStore
    @Environment(\.dismiss) private var dismiss
    let candidate: LeaderboardCandidate
    let onRecorded: () -> Void

    @State private var name = ""
    @FocusState private var focusesName: Bool

    var body: some View {
        RetroDialogFrame(title: "恭喜进入高手榜") {
            VStack(spacing: 18) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(AppTheme.gold)

                Text("您的财富 \(candidate.score.yuan) 已经进入北京富人前 \(candidate.rank) 名。")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))

                Text("您还被授予“\(candidate.honor)”。")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.gold.opacity(0.88))

                HStack(spacing: 12) {
                    Text("大名")
                        .foregroundStyle(AppTheme.textSecondary)
                    TextField("无名氏", text: $name)
                        .textFieldStyle(.plain)
                        .focused($focusesName)
                        .onSubmit(record)
                        .padding(.horizontal, 12)
                        .frame(width: 230, height: 36)
                        .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(Color.white.opacity(0.09), lineWidth: 1)
                        }
                }

                Button("写入高手榜") { record() }
                    .buttonStyle(RetroButtonStyle(accent: true))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .frame(width: 560, height: 390)
        .onAppear { focusesName = true }
    }

    private func record() {
        guard leaderboard.insert(
            name: name,
            score: candidate.score,
            health: candidate.health,
            reputation: candidate.reputation
        ) != nil else { return }
        store.markLeaderboardRecorded()
        onRecorded()
        dismiss()
    }
}

private enum RetroTradeMode {
    case buy
    case sell
}

private struct RetroTradeRequest: Identifiable {
    let id = UUID()
    let mode: RetroTradeMode
    let product: Product
    let maximum: Int
    let price: Int
    let cash: Int
}

private struct RetroTradeDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    let request: RetroTradeRequest
    @State private var quantity: Int

    init(request: RetroTradeRequest) {
        self.request = request
        _quantity = State(initialValue: request.maximum)
    }

    var body: some View {
        RetroDialogFrame(title: request.mode == .buy ? "买多少？" : "卖多少？") {
            VStack(spacing: 18) {
                if request.mode == .buy {
                    if request.maximum > 0 {
                        Text("您的现金是 \(request.cash) 元人民币，最多可以买 \(request.maximum) 个\(request.product.name)。")
                    } else {
                        Text("您的现金是 \(request.cash) 元人民币，您租的房子放满了东西，所以不能再进货了。\n为扩大生意规模，建议您去租更大的房子。")
                    }
                } else {
                    Text("您有 \(request.maximum) 个\(request.product.name)，想卖出多少？")
                }

                RetroNumberEntry(
                    label: request.mode == .buy ? "您想买多少？" : "您想卖出多少？",
                    value: $quantity,
                    maximum: request.maximum
                )

                HStack(spacing: 70) {
                    Button("确  定") {
                        let succeeded: Bool
                        switch request.mode {
                        case .buy:
                            succeeded = store.buy(productID: request.product.id, quantity: quantity)
                        case .sell:
                            succeeded = store.sell(productID: request.product.id, quantity: quantity)
                        }
                        if succeeded { dismiss() }
                    }
                    .buttonStyle(RetroButtonStyle(accent: true))
                    .disabled(quantity <= 0 || quantity > request.maximum)

                    Button(request.mode == .buy ? "取  消" : "放  弃") { dismiss() }
                        .buttonStyle(RetroButtonStyle())
                }
            }
        }
        .frame(width: 520, height: 250)
    }
}

private struct RetroBankDialog: View {
    private enum Operation {
        case deposit
        case withdraw
    }

    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var operation: Operation?
    @State private var amount = 0

    private var maximum: Int {
        operation == .deposit ? store.state.cash : store.state.bank
    }

    private var artworkName: String {
        switch operation {
        case .deposit: "bank-deposit"
        case .withdraw: "bank-withdraw"
        case nil: "service-bank"
        }
    }

    private var artworkTitle: String {
        switch operation {
        case .deposit: "柜台存款"
        case .withdraw: "柜台取款"
        case nil: "银行服务台"
        }
    }

    var body: some View {
        RetroDialogFrame(title: operation == nil ? "银行！" : "现金交易") {
            VStack(spacing: 18) {
                ServiceArtworkBanner(name: artworkName, title: artworkTitle, symbol: "building.columns.fill")
                Text("客户您好！您的现金是\(store.state.cash)，您的存款是\(store.state.bank)。请问您要……")

                if let operation {
                    RetroNumberEntry(
                        label: operation == .deposit ? "您存多少钱？" : "您提走多少钱？",
                        value: $amount,
                        maximum: maximum
                    )
                    HStack(spacing: 54) {
                        Button("确认交易") {
                            let success = operation == .deposit ? store.deposit(amount) : store.withdraw(amount)
                            if success { dismiss() }
                        }
                        .buttonStyle(RetroButtonStyle(accent: true))
                        .disabled(amount <= 0 || amount > maximum)
                        Button("取消交易") {
                            self.operation = nil
                        }
                        .buttonStyle(RetroButtonStyle())
                    }
                } else {
                    HStack(spacing: 28) {
                        Button("存  钱") {
                            operation = .deposit
                            amount = store.state.cash
                        }
                        .buttonStyle(RetroButtonStyle(accent: true))
                        Button("取  钱") {
                            operation = .withdraw
                            amount = store.state.bank
                        }
                        .buttonStyle(RetroButtonStyle())
                        Button("离  开") { dismiss() }
                            .buttonStyle(RetroButtonStyle())
                    }
                }
            }
        }
        .frame(width: 580, height: 390)
    }
}

private struct RetroPostOfficeDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var amount = 1

    private var maximum: Int { min(store.state.cash, store.state.debt) }

    var body: some View {
        RetroDialogFrame(title: "给村长还钱") {
            VStack(spacing: 18) {
                ServiceArtworkBanner(name: "service-post-office", title: "邮局汇款窗口", symbol: "envelope.fill")
                Text("村长在电话中说：\"铁牛，你欠俺\(store.state.debt)元，快还！\"")
                RetroNumberEntry(label: "您还多少？", value: $amount, maximum: maximum)
                HStack(spacing: 70) {
                    Button("确  定") {
                        if store.repay(amount) { dismiss() }
                    }
                    .buttonStyle(RetroButtonStyle(accent: true))
                    .disabled(amount <= 0 || amount > maximum)
                    Button("缓几天吧") { dismiss() }
                        .buttonStyle(RetroButtonStyle())
                }
            }
        }
        .frame(width: 580, height: 390)
        .onAppear { amount = maximum }
    }
}

private struct RetroPostOfficeReplyDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    let reply: PostOfficeReply

    var body: some View {
        RetroDialogFrame(title: reply.title) {
            VStack(spacing: 18) {
                ServiceArtworkBanner(name: reply.artworkName, title: reply.title, symbol: "phone.fill")
                Text("现有现金与存款 · \((store.state.cash + store.state.bank).yuan)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(AppTheme.gold)
                Text(reply.message)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .lineSpacing(4)
                Button("关上日记本") { dismiss() }
                    .buttonStyle(RetroButtonStyle(accent: true))
                    .keyboardShortcut(.defaultAction)
            }
        }
        .frame(width: 640, height: 410)
    }
}

private struct RetroHospitalDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var points = 1
    @State private var showsRefusal = false

    private var maximum: Int { max(0, 100 - store.state.health) }
    private var condition: HospitalCondition { HospitalCondition(health: store.state.health) }

    var body: some View {
        RetroDialogFrame(title: showsRefusal ? ServiceReply.hospitalRefused.title : "在医院里") {
            if showsRefusal {
                ServiceReplyContent(reply: .hospitalRefused) { dismiss() }
            } else {
                VStack(spacing: 15) {
                    ServiceArtworkBanner(name: condition.artworkName, title: "按伤势制定治疗", symbol: "cross.case.fill")
                    Text("大夫高兴地拍着手：“您的健康点数是\(store.state.health)，需要治疗的点数是\(maximum)。”")
                    Text("坚决抵制腐败！每个健康点数俺只收您3500元红包。")
                        .font(.system(size: 12, weight: .semibold))
                    RetroNumberEntry(label: "治疗点数：", value: $points, maximum: maximum)
                    Text("本次需要 \(points * 3_500) 元")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                    HStack(spacing: 58) {
                        Button("确 认") {
                            if points * 3_500 > store.state.cash {
                                showsRefusal = true
                            } else if store.heal(points: points) {
                                dismiss()
                            }
                        }
                        .buttonStyle(RetroButtonStyle(accent: true))
                        Button("你太黑了！俺告你去！") { dismiss() }
                            .buttonStyle(RetroButtonStyle())
                    }
                }
            }
        }
        .frame(width: 640, height: 455)
        .onAppear { points = maximum }
    }
}

private struct RetroAgencyDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    let offer: String
    @State private var showsCancellation = false

    var body: some View {
        RetroDialogFrame(title: showsCancellation ? ServiceReply.agencyCancelled.title : "租房中介") {
            if showsCancellation {
                ServiceReplyContent(reply: .agencyCancelled) { dismiss() }
            } else {
                VStack(spacing: 13) {
                    ServiceArtworkBanner(name: "service-agency", title: "扁子居租房中介", symbol: "house.and.flag.fill")
                    Text("欢迎来到北京“扁子居”租房中介公司！")
                        .font(.headline)
                    Text("我们的理念：免费看房，成交补款，童叟全欺，无耻无畏！")
                    Text("想把生意做大？您现在的房子只能放\(store.state.capacity)个物品，太小啦！")
                    Text(offer)
                        .fontWeight(.semibold)
                    HStack(spacing: 62) {
                        Button("成  交") {
                            if store.rentLargerHouse() { dismiss() }
                        }
                        .buttonStyle(RetroButtonStyle(accent: true))
                        Button("怕上当，下次吧") { showsCancellation = true }
                            .buttonStyle(RetroButtonStyle())
                    }
                }
            }
        }
        .frame(width: 650, height: 440)
    }
}

private struct RetroInternetCafeDialog: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    private var visitNumber: Int { min(3, store.state.internetCafeVisitCount + 1) }

    var body: some View {
        RetroDialogFrame(title: "街头网吧") {
            VStack(spacing: 12) {
                ServiceArtworkBanner(
                    name: "internet-visit\(visitNumber)",
                    title: "街头网吧 · 第 \(visitNumber) 次上网",
                    symbol: "desktopcomputer"
                )
                Text("请您在网吧选择做什么：")
                    .font(.headline)

                GroupBox("本游戏相关") {
                    Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
                        GridRow {
                            Text("给本游戏作者写信")
                            Link("mailto:guoxh@hotmail.com", destination: URL(string: "mailto:guoxh@hotmail.com")!)
                        }
                        GridRow {
                            Text("参加讨论组，得到最新版本和最新信息")
                            Link("BeijingHell 讨论组", destination: URL(string: "http://groups.yahoo.com/group/BeijingHell")!)
                        }
                        GridRow {
                            Text("访问“北京浮生记”主页")
                            Link("www.guoly.com", destination: URL(string: "http://www.guoly.com")!)
                        }
                    }
                    .padding(6)
                }

                GroupBox("游戏相关") {
                    HStack(spacing: 28) {
                        Link("免费游戏", destination: URL(string: "http://www.freegames.com")!)
                        Link("游戏开发", destination: URL(string: "http://www.gamedev.net/")!)
                    }
                    .padding(7)
                }

                Text("第 \(store.state.internetCafeVisitCount + 1) / 3 次访问 · 免费上网")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Button("离开网吧") {
                    if store.visitInternetCafe() { dismiss() }
                }
                .buttonStyle(RetroButtonStyle(accent: true))
            }
        }
        .frame(width: 720, height: 590)
    }
}

private struct ServiceReplyDialog: View {
    @Environment(\.dismiss) private var dismiss
    let reply: ServiceReply

    var body: some View {
        RetroDialogFrame(title: reply.title) {
            ServiceReplyContent(reply: reply) { dismiss() }
        }
        .frame(width: 640, height: 410)
    }
}

private struct ServiceReplyContent: View {
    let reply: ServiceReply
    let close: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ServiceArtworkBanner(name: reply.artworkName, title: reply.title, symbol: reply.symbol)
            Text(reply.message)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            Button("关上日记本") { close() }
                .buttonStyle(RetroButtonStyle(accent: true))
                .keyboardShortcut(.defaultAction)
        }
    }
}

private struct RetroNumberEntry: View {
    let label: String
    @Binding var value: Int
    let maximum: Int

    var body: some View {
        HStack(spacing: 10) {
            Text(label)
                .frame(minWidth: 100, alignment: .trailing)
            TextField("0", value: $value, format: .number)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .frame(width: 110)
                .padding(.horizontal, 10)
                .frame(height: 34)
                .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }
            VStack(spacing: 1) {
                Button("▲") { value = min(maximum, value + 1) }
                Button("▼") { value = max(0, value - 1) }
            }
            .buttonStyle(RetroTinyButtonStyle())
            Button("最多 \(maximum)") { value = maximum }
                .buttonStyle(.link)
                .disabled(maximum <= 0)
        }
        .onChange(of: value) { _, newValue in
            if newValue < 0 { value = 0 }
            if newValue > maximum { value = maximum }
        }
    }
}

private struct RetroDialogFrame<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                Circle()
                    .fill(AppTheme.accent)
                    .frame(width: 7, height: 7)
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, 18)
            .frame(height: 44)
            .background(Color.white.opacity(0.035))
            content
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(.white.opacity(0.88))
                .background(Color(red: 0.035, green: 0.052, blue: 0.070))
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        }
        .presentationBackground(Color(red: 0.035, green: 0.052, blue: 0.070))
    }
}

private struct RetroEventOverlay: View {
    @EnvironmentObject private var audio: AudioManager
    let notice: GameNotice
    let close: () -> Void

    private var dialogTitle: String {
        if notice.kind == .market { return "北京新闻" }
        if notice.kind == .success, notice.artworkName != nil { return notice.title }
        return "我在北京的岁月"
    }

    private var closeTitle: String {
        if notice.kind == .market { return "确  定" }
        if notice.kind == .success { return "完成" }
        return "关上日记本"
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.36)
                .ignoresSafeArea()
            RetroDialogFrame(title: dialogTitle) {
                VStack(spacing: 16) {
                    if let artworkName = notice.artworkName {
                        EventArtworkBanner(name: artworkName, notice: notice)
                    } else {
                        Image(systemName: notice.kind == .market ? "newspaper.fill" : "book.closed.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(notice.kind == .market ? Color.blue : Color.brown)
                    }
                    Text(notice.message)
                        .font(.system(size: 14, weight: .medium))
                        .lineSpacing(4)
                        .frame(maxWidth: 610)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(closeTitle) { close() }
                        .buttonStyle(RetroButtonStyle(accent: true))
                        .keyboardShortcut(.defaultAction)
                }
            }
            .frame(width: notice.artworkName == nil ? 600 : 720, height: notice.artworkName == nil ? 280 : 520)
            .shadow(color: .black.opacity(0.45), radius: 24, y: 12)
        }
        .onAppear { audio.play(for: notice) }
    }
}

private struct ServiceArtworkBanner: View {
    let name: String
    let title: String
    let symbol: String

    private var artwork: NSImage? {
        GeneratedArtworkCache.image(named: name)
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let artwork {
                Image(nsImage: artwork)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [AppTheme.panel, Color.black.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            LinearGradient(
                colors: [.clear, Color.black.opacity(0.82)],
                startPoint: .center,
                endPoint: .bottom
            )

            Label(title, systemImage: symbol)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(0.5)
                .foregroundStyle(.white.opacity(0.94))
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(.black.opacity(0.42), in: Capsule())
                .padding(13)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 128)
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color.white.opacity(0.11), lineWidth: 1)
        }
        .compositingGroup()
    }
}

private struct EventArtworkBanner: View {
    let name: String
    let notice: GameNotice

    private var artwork: NSImage? {
        GeneratedArtworkCache.image(named: name)
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let artwork {
                Image(nsImage: artwork)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [AppTheme.panel, Color.black.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            LinearGradient(
                colors: [.clear, Color.black.opacity(0.76)],
                startPoint: .center,
                endPoint: .bottom
            )

            Label(
                notice.kind == .success ? "第 \(notice.day) 天 · 服务回执" : "第 \(notice.day) 天 · 事件现场",
                systemImage: notice.kind.symbol
            )
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(0.6)
                .foregroundStyle(.white.opacity(0.92))
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(.black.opacity(0.38), in: Capsule())
                .padding(14)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.11), lineWidth: 1)
        }
        .compositingGroup()
    }
}

@MainActor
private enum GeneratedArtworkCache {
    private static var images: [String: NSImage] = [:]

    static func image(named name: String) -> NSImage? {
        if let image = images[name] { return image }
        guard let url = ResourceLocator.bundle.url(
            forResource: name,
            withExtension: "png",
            subdirectory: "Events"
        ), let image = NSImage(contentsOf: url) else { return nil }
        images[name] = image
        return image
    }
}

private struct LegacyImage: View {
    let name: String

    var body: some View {
        if let url = ResourceLocator.bundle.url(forResource: name, withExtension: "png", subdirectory: "Legacy"),
           let image = NSImage(contentsOf: url) {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
        } else {
            Color.clear
        }
    }
}

private extension View {
    func retroBevel() -> some View {
        overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.70)).frame(height: 2) }
            .overlay(alignment: .leading) { Rectangle().fill(Color.white.opacity(0.58)).frame(width: 2) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.black.opacity(0.38)).frame(height: 2) }
            .overlay(alignment: .trailing) { Rectangle().fill(Color.black.opacity(0.33)).frame(width: 2) }
    }

    func retroSunken() -> some View {
        overlay(alignment: .top) { Rectangle().fill(Color.black.opacity(0.48)).frame(height: 2) }
            .overlay(alignment: .leading) { Rectangle().fill(Color.black.opacity(0.38)).frame(width: 2) }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.white.opacity(0.62)).frame(height: 2) }
            .overlay(alignment: .trailing) { Rectangle().fill(Color.white.opacity(0.55)).frame(width: 2) }
    }

    func retroTableBorder() -> some View {
        background(Color.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(0.055), lineWidth: 1)
            }
    }

    func retroTableHeader() -> some View {
        font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .frame(height: 24)
            .foregroundStyle(AppTheme.textSecondary)
            .background(Color.white.opacity(0.035))
    }
}
