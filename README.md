# 北京浮生记 · Mac

A native, modern macOS port of
[`chrisguo/beijing_fushengji`](https://github.com/chrisguo/beijing_fushengji).
The original Windows XP / Visual C++ 6 MFC application has been rebuilt in
Swift rather than wrapped or emulated.

## Highlights

- Native SwiftUI macOS interface with a modern dark dashboard, dual
  market/inventory reports, live status cards, the source-faithful subway map,
  a service dock, activity summary, and the classic “老板来了” cover screen.
- A full-window `MTKView` renders the animated city grid, glow, shimmer, and
  grain through a custom Metal shader at an efficient background cadence of
  30 FPS. Metal rendering is kept off the SwiftUI update path.
- The original PCM WAV library is bundled and mapped back to buying, selling,
  travel, doors, all 12 injury events, debt punishment, and game endings,
  with persistent mute and volume controls.
- Thirty-two generated editorial illustrations turn random events and every
  bank, hospital, post office, rental-agency, and internet-cafe outcome into a
  state-specific cinematic card; debt-free village-chief replies keep distinct
  art and source-faithful dialogue for all five wealth tiers.
- Five original editorial event illustrations give market booms, crashes,
  windfalls, street danger, and money-loss stories distinct visual cards while
  preserving the source text and rules.
- Source-faithful 40-day economy: all 18 commercial events, 12 health events,
  seven property-loss events, optional bank hacking, forced hospitalization,
  oversized-debt punishment, and final-day liquidation.
- Separate original-style workflows for bank deposits/withdrawals, post-office
  debt repayment, hospital treatment, rental-agency expansion, and the
  three-visit street internet cafe.
- Persistent source-faithful top-10 leaderboard with the original seeded
  masters, score/health/reputation columns, and automatic end-game entry.
- Original balance anchors preserved: ¥2,000 cash, ¥5,000 base debt (¥5,500
  after the source's initial 10% interest pass), 100 inventory slots, 10% daily
  debt interest, and 1% daily savings interest.
- 25 deterministic engine tests cover every original event table, each
  trading/service rule, save compatibility, and the original leaderboard rules.

## Build and run

Requirements: macOS 14 or newer and Xcode 16 or newer.

```sh
swift test
./scripts/build-app.sh
open "build/Beijing Fushengji.app"
```

You can also open `Package.swift` directly in Xcode and run the
`BeijingFushengji` executable target.

## Architecture

- `GameEngine.swift` is the pure state/economy engine and deterministic random
  event system.
- `RetroContentView.swift` contains the source-inspired dashboard, subway map,
  transaction dialogs, service windows, news, and diary overlays.
- `Leaderboard.swift` owns top-10 ranking, reputation titles, and persistence.
- `MetalCityView.swift` owns the Metal pipeline and real-time GPU shader.
- `scripts/build-app.sh` builds, icons, bundles, and ad-hoc signs the app.

## Attribution and license

Based on 北京浮生记 v1.2.2 by 郭祥昊 (`chrisguo`). This repository is a modified
work released under the GNU General Public License v2. See [NOTICE.md](NOTICE.md)
and [LICENSE](LICENSE). It comes without warranty.
