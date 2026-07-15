import SwiftUI

struct ModernContentView: View {
    @EnvironmentObject private var store: GameStore
    @State private var showsFinance = false
    @State private var showsHospital = false
    @State private var showsNewGameConfirmation = false

    var body: some View {
        ZStack {
            MetalCityView(pulse: store.eventPulse)
                .ignoresSafeArea()

            LinearGradient(
                colors: [.black.opacity(0.04), .black.opacity(0.30)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                header
                metrics

                HStack(alignment: .top, spacing: 18) {
                    VStack(spacing: 18) {
                        LocationStrip()
                        MarketPanel()
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 18) {
                        PortfolioPanel()
                        ActivityPanel()
                    }
                    .frame(width: 330)
                }
                .frame(maxHeight: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 22)

            if store.state.isGameOver {
                GameOverOverlay()
            }
        }
        .frame(minWidth: 1050, minHeight: 680)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: 0)
        }
        .sheet(isPresented: $showsFinance) {
            FinanceCenterView()
                .environmentObject(store)
        }
        .sheet(isPresented: $showsHospital) {
            HospitalView()
                .environmentObject(store)
        }
        .alert("无法完成", isPresented: errorBinding) {
            Button("好", role: .cancel) {}
        } message: {
            Text(store.presentedError ?? "发生了未知错误。")
        }
        .alert("开始新游戏？", isPresented: $showsNewGameConfirmation) {
            Button("取消", role: .cancel) {}
            Button("重新开始", role: .destructive) { store.newGame() }
        } message: {
            Text("当前进度将被覆盖。")
        }
        .environment(\.colorScheme, .dark)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.presentedError != nil },
            set: { if !$0 { store.presentedError = nil } }
        )
    }

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(AppTheme.accent.opacity(0.13))
                Image(systemName: "building.2.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
            }
            .frame(width: 44, height: 44)
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(AppTheme.accent.opacity(0.24), lineWidth: 1)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("北京浮生记")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                Text("BEIJING FUSHENGJI · MAC EDITION")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(1.35)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            MetalBadge()
                .padding(.leading, 4)

            Spacer()

            Button {
                showsFinance = true
            } label: {
                Label("金融中心", systemImage: "building.columns.fill")
            }
            .buttonStyle(HeaderButtonStyle())

            Button {
                showsHospital = true
            } label: {
                Label("医院", systemImage: "cross.case.fill")
            }
            .buttonStyle(HeaderButtonStyle())

            Button {
                showsNewGameConfirmation = true
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .frame(width: 18)
            }
            .buttonStyle(HeaderButtonStyle())
            .help("开始新游戏")
        }
    }

    private var metrics: some View {
        HStack(spacing: 10) {
            MetricCard(label: "现金", value: store.state.cash.yuan, symbol: "banknote.fill")
            MetricCard(label: "存款", value: store.state.bank.yuan, symbol: "building.columns.fill", tint: .cyan)
            MetricCard(label: "债务", value: store.state.debt.yuan, symbol: "creditcard.fill", tint: AppTheme.warning)
            MetricCard(label: "健康", value: "\(store.state.health)%", symbol: "heart.fill", tint: store.state.health < 30 ? AppTheme.warning : .pink)
            MetricCard(label: "净资产", value: store.state.netWorth.yuan, symbol: "chart.pie.fill", tint: store.state.netWorth >= 0 ? AppTheme.gold : AppTheme.warning)
        }
    }
}

private struct HeaderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(configuration.isPressed ? AppTheme.accent : .white.opacity(0.84))
            .padding(.horizontal, 13)
            .frame(height: 36)
            .background(Color.white.opacity(configuration.isPressed ? 0.10 : 0.055), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
            }
    }
}

struct LocationStrip: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        VStack(spacing: 14) {
            SectionLabel(
                title: "地铁市场",
                detail: "移动会推进一天 · 当前 \(store.state.currentLocation.name)"
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(Location.all.enumerated()), id: \.element.id) { index, location in
                        HStack(spacing: 0) {
                            if index > 0 {
                                Rectangle()
                                    .fill(location.line == "1号线" ? AppTheme.warning.opacity(0.52) : AppTheme.accentSoft.opacity(0.66))
                                    .frame(width: 19, height: 2)
                            }

                            Button {
                                store.travel(to: location.id)
                            } label: {
                                VStack(spacing: 7) {
                                    ZStack {
                                        Circle()
                                            .fill(location.id == store.state.locationID ? AppTheme.accent : Color(red: 0.08, green: 0.11, blue: 0.13))
                                            .frame(width: 20, height: 20)
                                        Circle()
                                            .stroke(location.id == store.state.locationID ? .white.opacity(0.9) : .white.opacity(0.24), lineWidth: 2)
                                            .frame(width: 12, height: 12)
                                    }
                                    .shadow(color: location.id == store.state.locationID ? AppTheme.accent.opacity(0.55) : .clear, radius: 7)

                                    Text(location.name)
                                        .font(.system(size: 11, weight: location.id == store.state.locationID ? .bold : .medium))
                                        .foregroundStyle(location.id == store.state.locationID ? .white : .white.opacity(0.56))
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(location.id == store.state.locationID || store.state.isGameOver)
                            .help(location.id == store.state.locationID ? "当前地点" : "前往 \(location.name)（推进一天）")
                        }
                    }
                }
                .padding(.horizontal, 2)
                .padding(.bottom, 2)
            }
        }
        .glassPanel(padding: 16)
    }
}

struct MarketPanel: View {
    @EnvironmentObject private var store: GameStore

    private var products: [Product] {
        Product.catalog.filter { store.state.prices[$0.id] != nil }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    SectionLabel(title: "今日行情")
                    Text("黑市报价 · 每次换乘都会刷新")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                HStack(spacing: 6) {
                    Text("DAY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(String(format: "%02d", store.state.day))
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(AppTheme.accent)
                    Text("/ 40")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(AppTheme.accent.opacity(0.08), in: Capsule())
            }

            HStack(spacing: 12) {
                Text("商品")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("行情")
                    .frame(width: 82, alignment: .trailing)
                Text("持有")
                    .frame(width: 48, alignment: .trailing)
                Text("数量 / 操作")
                    .frame(width: 222, alignment: .trailing)
            }
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .padding(.horizontal, 12)

            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(products) { product in
                        MarketRow(product: product)
                    }
                }
                .padding(.trailing, 3)
            }
        }
        .glassPanel(padding: 16)
    }
}

private struct MarketRow: View {
    @EnvironmentObject private var store: GameStore
    let product: Product
    @State private var quantity = 1

    private var price: Int { store.state.prices[product.id] ?? 0 }
    private var holding: Holding? { store.state.holdings[product.id] }

    private var trend: (symbol: String, color: Color, label: String) {
        guard let previous = store.state.previousPrices[product.id], previous > 0 else {
            return ("minus", AppTheme.textSecondary, "NEW")
        }
        let change = Double(price - previous) / Double(previous)
        if change > 0.015 {
            return ("arrow.up.right", AppTheme.accent, "+\(Int(change * 100))%")
        } else if change < -0.015 {
            return ("arrow.down.right", AppTheme.warning, "\(Int(change * 100))%")
        }
        return ("minus", AppTheme.textSecondary, "0%")
    }

    private var maxBuy: Int {
        guard price > 0 else { return 0 }
        return min(store.state.cash / price, store.state.availableCapacity)
    }

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 11) {
                Image(systemName: product.symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.78))
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.name)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    Text(product.category)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 2) {
                Text(price.yuan)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Label(trend.label, systemImage: trend.symbol)
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(trend.color)
                    .labelStyle(.titleAndIcon)
            }
            .frame(width: 82, alignment: .trailing)

            Text("\(holding?.quantity ?? 0)")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle((holding?.quantity ?? 0) > 0 ? AppTheme.gold : AppTheme.textSecondary)
                .frame(width: 48, alignment: .trailing)

            HStack(spacing: 7) {
                HStack(spacing: 4) {
                    Button {
                        quantity = max(1, quantity - 1)
                    } label: {
                        Image(systemName: "minus")
                    }
                    Text("\(quantity)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .frame(minWidth: 22)
                    Button {
                        quantity = min(999, quantity + 1)
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                .buttonStyle(MiniControlButtonStyle())

                Button("卖") {
                    store.sell(productID: product.id, quantity: quantity)
                }
                .buttonStyle(TradeButtonStyle(tint: AppTheme.warning, filled: false))
                .disabled((holding?.quantity ?? 0) < quantity || store.state.isGameOver)

                Button("买") {
                    store.buy(productID: product.id, quantity: quantity)
                }
                .buttonStyle(TradeButtonStyle(tint: AppTheme.accent, filled: true))
                .disabled(maxBuy < quantity || store.state.isGameOver)
            }
            .frame(width: 222, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color.white.opacity(0.045), lineWidth: 1)
        }
    }
}

private struct MiniControlButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(.white.opacity(configuration.isPressed ? 1 : 0.62))
            .frame(width: 20, height: 24)
            .contentShape(Rectangle())
    }
}

private struct TradeButtonStyle: ButtonStyle {
    let tint: Color
    let filled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(filled ? Color.black.opacity(0.78) : tint)
            .frame(width: 38, height: 28)
            .background(filled ? tint.opacity(configuration.isPressed ? 0.68 : 0.94) : tint.opacity(configuration.isPressed ? 0.18 : 0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                if !filled {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(tint.opacity(0.42), lineWidth: 1)
                }
            }
    }
}

struct PortfolioPanel: View {
    @EnvironmentObject private var store: GameStore

    private var holdings: [(Product, Holding)] {
        Product.catalog.compactMap { product in
            store.state.holdings[product.id].map { (product, $0) }
        }
    }

    var body: some View {
        VStack(spacing: 13) {
            SectionLabel(title: "我的行囊", detail: "\(store.state.occupiedCapacity) / \(store.state.capacity)")

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.06))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accentSoft, AppTheme.accent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * min(1, CGFloat(store.state.occupiedCapacity) / CGFloat(max(1, store.state.capacity))))
                }
            }
            .frame(height: 5)

            if holdings.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "shippingbox")
                        .font(.title3)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text("还没有持仓")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            } else {
                VStack(spacing: 9) {
                    ForEach(holdings, id: \.0.id) { product, holding in
                        HStack(spacing: 9) {
                            Image(systemName: product.symbol)
                                .font(.system(size: 11))
                                .foregroundStyle(AppTheme.gold)
                                .frame(width: 24, height: 24)
                                .background(AppTheme.gold.opacity(0.08), in: RoundedRectangle(cornerRadius: 7))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(product.shortName)
                                    .font(.system(size: 11, weight: .semibold))
                                Text("均价 \(holding.averageCost.yuan)")
                                    .font(.system(size: 9))
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                            Spacer()
                            Text("× \(holding.quantity)")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }
                    }
                }
            }

            Divider().overlay(Color.white.opacity(0.07))
            HStack {
                Text("估算市值")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                Spacer()
                Text(store.state.inventoryValue.yuan)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.gold)
                    .monospacedDigit()
            }
        }
        .glassPanel(padding: 16)
    }
}

struct ActivityPanel: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        VStack(spacing: 12) {
            SectionLabel(title: "城市动态", detail: "最近事件")

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(store.state.notices.prefix(14)) { notice in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: notice.kind.symbol)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(color(for: notice.kind))
                                .frame(width: 25, height: 25)
                                .background(color(for: notice.kind).opacity(0.09), in: Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(notice.title)
                                        .font(.system(size: 11, weight: .semibold))
                                        .lineLimit(1)
                                    Spacer(minLength: 5)
                                    Text("D\(notice.day)")
                                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                                        .foregroundStyle(AppTheme.textSecondary)
                                }
                                Text(notice.message)
                                    .font(.system(size: 10))
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .lineLimit(3)
                                    .lineSpacing(2)
                            }
                        }
                        .padding(.vertical, 9)

                        Divider().overlay(Color.white.opacity(0.055))
                    }
                }
            }
        }
        .frame(maxHeight: .infinity)
        .glassPanel(padding: 16)
    }

    private func color(for kind: NoticeKind) -> Color {
        switch kind {
        case .warning: AppTheme.warning
        case .success: AppTheme.accent
        case .market: AppTheme.gold
        case .travel: .cyan
        case .system: .purple
        }
    }
}

struct FinanceCenterView: View {
    enum Action: String, CaseIterable, Identifiable {
        case deposit = "存款"
        case withdraw = "取款"
        case repay = "还债"
        var id: String { rawValue }
    }

    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var action = Action.repay
    @State private var amount = 1_000

    private var maximum: Int {
        switch action {
        case .deposit: store.state.cash
        case .withdraw: store.state.bank
        case .repay: min(store.state.cash, store.state.debt)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("金融中心")
                        .font(.title2.bold())
                    Text("存款每日 1% · 债务每日 10%")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("完成") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }

            HStack(spacing: 10) {
                MetricCard(label: "现金", value: store.state.cash.yuan, symbol: "banknote.fill")
                MetricCard(label: "存款", value: store.state.bank.yuan, symbol: "building.columns.fill", tint: .cyan)
                MetricCard(label: "债务", value: store.state.debt.yuan, symbol: "creditcard.fill", tint: AppTheme.warning)
            }

            Picker("操作", selection: $action) {
                ForEach(Action.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)

            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("金额")
                        .font(.headline)
                    Spacer()
                    Button("全部 \(maximum.yuan)") { amount = maximum }
                        .buttonStyle(.link)
                }

                HStack(spacing: 10) {
                    Text("¥")
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.accent)
                    TextField("金额", value: $amount, format: .number)
                        .textFieldStyle(.plain)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
                .padding(14)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Button(action.rawValue) {
                switch action {
                case .deposit: store.deposit(amount)
                case .withdraw: store.withdraw(amount)
                case .repay: store.repay(amount)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.accent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
            .disabled(amount <= 0 || amount > maximum || store.state.isGameOver)
        }
        .padding(26)
        .frame(width: 560, height: 440)
        .preferredColorScheme(.dark)
        .onChange(of: action) { _, _ in amount = min(1_000, maximum) }
    }
}

struct HospitalView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var points = 1

    private var maximum: Int {
        min(100 - store.state.health, store.state.cash / 3_500)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("协和门诊")
                        .font(.title2.bold())
                    Text("每恢复 1 点健康需 ¥3,500")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("完成") { dismiss() }
            }

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.07), lineWidth: 14)
                Circle()
                    .trim(from: 0, to: CGFloat(store.state.health) / 100)
                    .stroke(
                        store.state.health < 30 ? AppTheme.warning : AppTheme.accent,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text("\(store.state.health)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("健康")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 150, height: 150)
            .frame(maxWidth: .infinity)

            Stepper("恢复 \(points) 点 · \((points * 3_500).yuan)", value: $points, in: 1...max(1, maximum))
                .font(.headline)

            Button("接受治疗") {
                store.heal(points: points)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.accent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
            .disabled(maximum <= 0 || points > maximum || store.state.isGameOver)
        }
        .padding(26)
        .frame(width: 460, height: 500)
        .preferredColorScheme(.dark)
    }
}

struct GameOverOverlay: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)

            VStack(spacing: 18) {
                Image(systemName: store.state.netWorth >= 0 ? "trophy.fill" : "sunset.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(store.state.netWorth >= 0 ? AppTheme.gold : AppTheme.warning)
                Text("四十天，浮生一梦")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                Text("最终净资产")
                    .font(.callout)
                    .foregroundStyle(AppTheme.textSecondary)
                Text(store.state.netWorth.yuan)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(store.state.netWorth >= 0 ? AppTheme.accent : AppTheme.warning)
                    .monospacedDigit()
                Text(store.state.netWorth >= 0 ? "你带着盈余离开了北京。" : "债务仍未还清，但故事可以重来。")
                    .foregroundStyle(.white.opacity(0.68))
                Button("再来一局") { store.newGame() }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 60)
            .padding(.vertical, 42)
            .background(AppTheme.panel, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.5), radius: 45, y: 20)
        }
    }
}
