import AVFoundation
import Foundation

enum SoundEffect: String, Sendable {
    case buy
    case money
    case shutDoor = "shutdoor"
    case openDoor = "opendoor"
    case hospital = "hos"
    case miss
    case level
    case death
    case airport = "Airport"
    case hit
    case kill
    case flee
    case dog
    case traffic = "harley"
    case electric = "el"
    case pollution = "vomit"
    case heat = "lan"
    case breath
}

@MainActor
final class AudioManager: ObservableObject {
    @Published var isMuted: Bool {
        didSet { defaults.set(isMuted, forKey: muteKey) }
    }

    @Published var volume: Double {
        didSet { defaults.set(volume, forKey: volumeKey) }
    }

    private var players: [AVAudioPlayer] = []
    private let defaults: UserDefaults
    private let muteKey = "beijing-fushengji.audio.muted"
    private let volumeKey = "beijing-fushengji.audio.volume"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isMuted = defaults.bool(forKey: muteKey)
        volume = defaults.object(forKey: volumeKey) == nil ? 0.72 : defaults.double(forKey: volumeKey)
    }

    func play(_ effect: SoundEffect) {
        play(named: effect.rawValue)
    }

    func play(named name: String) {
        guard !isMuted,
              let url = ResourceLocator.bundle.url(forResource: name, withExtension: "wav", subdirectory: "Sounds")
        else { return }

        do {
            players.removeAll(where: { !$0.isPlaying })
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = Float(max(0, min(1, volume)))
            player.prepareToPlay()
            player.play()
            players.append(player)
        } catch {
            assertionFailure("Could not play original sound \(name).wav: \(error)")
        }
    }

    func play(for notice: GameNotice) {
        if let soundName = notice.soundName {
            play(named: soundName)
        } else if notice.title.contains("买入") {
            play(.buy)
        } else if notice.title.contains("卖出") {
            play(.money)
        } else if notice.title.contains("街头意外") {
            let eventSounds: [SoundEffect] = [.hit, .kill, .flee, .dog, .traffic, .electric, .pollution, .heat, .breath]
            play(eventSounds.randomElement() ?? .hit)
        } else if notice.title.contains("债务警报") {
            play(.kill)
        } else if notice.title.contains("本局结束") {
            play(notice.message.contains("健康归零") ? .death : .airport)
        }
    }
}
