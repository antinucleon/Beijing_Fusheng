import SwiftUI

@main
struct BeijingFushengjiApp: App {
    @StateObject private var store = GameStore()
    @StateObject private var audio = AudioManager()
    @StateObject private var leaderboard = LeaderboardStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(audio)
                .environmentObject(leaderboard)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 820)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新游戏") {
                    store.newGame()
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }

        Settings {
            AboutSettingsView()
                .frame(width: 480, height: 340)
                .preferredColorScheme(.dark)
        }
    }
}

struct AboutSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(systemName: "building.2.crop.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(AppTheme.accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text("北京浮生记 · Mac")
                        .font(.title2.bold())
                    Text("Modern native port · Metal + SwiftUI")
                        .foregroundStyle(.secondary)
                }
            }

            Divider()
            Text("基于郭祥昊（chrisguo）的《北京浮生记》v1.2.2 重构。保留 40 天、8 类商品、旅行换市、债务利息与随机事件等核心机制。")
                .font(.body)
                .lineSpacing(4)
            Text("原作及本移植版本依照 GNU General Public License v2 发布，不提供任何担保。")
                .font(.callout)
                .foregroundStyle(.secondary)
            Link("查看原始项目", destination: URL(string: "https://github.com/chrisguo/beijing_fushengji")!)
                .foregroundStyle(AppTheme.accent)
            Spacer()
        }
        .padding(28)
    }
}
