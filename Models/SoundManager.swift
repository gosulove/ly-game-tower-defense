import Foundation
import AVFoundation

/// 遊戲戰鬥與操作音效類型
public enum GameSoundEffect: String, CaseIterable {
    case towerBuild
    case towerUpgrade
    case towerSell
    case arrowShoot
    case catapultExplosion
    case frostSlow
    case meleeSlash
    case enemyDefeat
    case skillRollingBoulder
    case skillReinforcements
    case gateLeakWarning
    case victoryFanfare
}

/// 輕量低延遲戰鬥音效管理器（使用 AVAudioEngine + 記憶體合成波形，無需外部音檔即可即時發聲；並預留 BGM 介面）
public final class SoundManager {
    public static let shared = SoundManager()

    private static let sfxEnabledKey = "ly_td_sfx_enabled_v1"
    private static let bgmEnabledKey = "ly_td_bgm_enabled_v1"

    public private(set) var isSFXEnabled: Bool
    public private(set) var isBGMEnabled: Bool

    private let engine = AVAudioEngine()
    private var playerNodes: [AVAudioPlayerNode] = []
    private var nextPlayerIndex: Int = 0
    private var buffers: [GameSoundEffect: AVAudioPCMBuffer] = [:]
    private var lastPlayTimestamps: [GameSoundEffect: TimeInterval] = [:]
    private let audioQueue = DispatchQueue(label: "com.leongyutrading.lygametowerdefense.sound", qos: .userInteractive)
    private let sampleRate: Double = 44_100
    private var isEngineConfigured = false

    // 預留 BGM 播放器（本階段暫不載入或播放背景音樂）
    private var bgmPlayer: AVAudioPlayer?

    private init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.sfxEnabledKey) == nil {
            self.isSFXEnabled = true
        } else {
            self.isSFXEnabled = defaults.bool(forKey: Self.sfxEnabledKey)
        }
        if defaults.object(forKey: Self.bgmEnabledKey) == nil {
            self.isBGMEnabled = true
        } else {
            self.isBGMEnabled = defaults.bool(forKey: Self.bgmEnabledKey)
        }

        audioQueue.async { [weak self] in
            self?.setupAudioEngine()
        }
    }

    // MARK: - Public SFX API

    public func play(_ effect: GameSoundEffect) {
        guard isSFXEnabled else { return }
        audioQueue.async { [weak self] in
            self?.playInternal(effect)
        }
    }

    public func setSFXEnabled(_ enabled: Bool) {
        isSFXEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: Self.sfxEnabledKey)
    }

    // MARK: - Reserved BGM API（暫不啟用背景音樂，供後續版本匯入音檔使用）

    public func playBGM(named fileName: String, fileExtension: String = "mp3", volume: Float = 0.45) {
        guard isBGMEnabled else { return }
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
            return
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = volume
            player.prepareToPlay()
            player.play()
            bgmPlayer = player
        } catch {
            // 音檔尚未加入或播放失敗時靜默忽略
        }
    }

    public func stopBGM() {
        bgmPlayer?.stop()
        bgmPlayer = nil
    }

    public func setBGMEnabled(_ enabled: Bool) {
        isBGMEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: Self.bgmEnabledKey)
        if !enabled {
            bgmPlayer?.pause()
        } else {
            bgmPlayer?.play()
        }
    }

    // MARK: - Engine Setup & Playback

    private func setupAudioEngine() {
        guard !isEngineConfigured else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            // 使用 ambient 類別：尊重 iPhone 靜音開關且不中斷其他音樂
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }

        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            return
        }

        let poolCount = 8
        for _ in 0..<poolCount {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            playerNodes.append(node)
        }
        engine.mainMixerNode.outputVolume = 0.65

        synthesizeAllBuffers(format: format)

        do {
            try engine.start()
            isEngineConfigured = true
        } catch {
            isEngineConfigured = false
        }
    }

    private func playInternal(_ effect: GameSoundEffect) {
        if !isEngineConfigured {
            setupAudioEngine()
        }
        guard isEngineConfigured, let buffer = buffers[effect], !playerNodes.isEmpty else { return }

        let now = ProcessInfo.processInfo.systemUptime
        let minInterval = throttleInterval(for: effect)
        if let last = lastPlayTimestamps[effect], (now - last) < minInterval {
            return
        }
        lastPlayTimestamps[effect] = now

        if !engine.isRunning {
            try? engine.start()
        }

        let player = playerNodes[nextPlayerIndex]
        nextPlayerIndex = (nextPlayerIndex + 1) % playerNodes.count

        player.stop()
        player.volume = volume(for: effect)
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        player.play()
    }

    private func throttleInterval(for effect: GameSoundEffect) -> TimeInterval {
        switch effect {
        case .arrowShoot: return 0.065
        case .meleeSlash: return 0.085
        case .enemyDefeat: return 0.06
        case .frostSlow: return 0.12
        case .catapultExplosion: return 0.10
        default: return 0.04
        }
    }

    private func volume(for effect: GameSoundEffect) -> Float {
        switch effect {
        case .arrowShoot: return 0.36
        case .meleeSlash: return 0.34
        case .enemyDefeat: return 0.42
        case .frostSlow: return 0.42
        case .catapultExplosion: return 0.62
        case .skillRollingBoulder: return 0.78
        case .skillReinforcements: return 0.68
        case .gateLeakWarning: return 0.72
        case .towerBuild, .towerUpgrade, .towerSell: return 0.58
        case .victoryFanfare: return 0.72
        }
    }

    // MARK: - Procedural Waveform Synthesis

    private func synthesizeAllBuffers(format: AVAudioFormat) {
        // 1. 建造防禦塔：溫潤木擊 + 五聲亮音 (C5 -> G5)
        buffers[.towerBuild] = makeBuffer(format: format, duration: 0.19) { t, dur in
            let thud = sin(2 * .pi * (160 - 90 * t / dur) * t) * exp(-t * 28) * 0.65
            let chimeFreq = t < 0.07 ? 523.25 : 783.99
            let chime = sin(2 * .pi * chimeFreq * t) * exp(-max(0, t - 0.02) * 16) * 0.45
            return thud + chime
        }

        // 2. 升級防禦塔：明亮古風五聲上行琶音 (C5 -> E5 -> G5 -> C6)
        buffers[.towerUpgrade] = makeBuffer(format: format, duration: 0.34) { t, _ in
            let notes: [(Double, Double)] = [(0.0, 523.25), (0.07, 659.25), (0.14, 783.99), (0.21, 1046.5)]
            var sum = 0.0
            for (start, freq) in notes where t >= start {
                let dt = t - start
                sum += (sin(2 * .pi * freq * dt) + 0.3 * sin(4 * .pi * freq * dt)) * exp(-dt * 14) * 0.32
            }
            return sum
        }

        // 3. 出售防禦塔：清脆銅錢落袋雙響
        buffers[.towerSell] = makeBuffer(format: format, duration: 0.24) { t, _ in
            var s = 0.0
            if t >= 0 {
                s += sin(2 * .pi * 1318.5 * t) * exp(-t * 24) * 0.45
            }
            if t >= 0.075 {
                let dt = t - 0.075
                s += (sin(2 * .pi * 1760.0 * dt) + 0.4 * sin(2 * .pi * 2637.0 * dt)) * exp(-dt * 18) * 0.42
            }
            return s
        }

        // 4. 射箭 / 連弩：清脆弓弦撥動 + 箭矢破風
        buffers[.arrowShoot] = makeBuffer(format: format, duration: 0.085) { t, dur in
            let p = t / dur
            let twang = sin(2 * .pi * (680 - 340 * p) * t) * exp(-t * 42) * 0.5
            let air = (Double.random(in: -1...1) * 0.28) * exp(-t * 36)
            return twang + air
        }

        // 5. 投石塔爆炸：低頻衝擊波 + 碎石爆裂聲
        buffers[.catapultExplosion] = makeBuffer(format: format, duration: 0.30) { t, dur in
            let p = t / dur
            let boom = sin(2 * .pi * (125 - 82 * p) * t) * exp(-t * 11) * 0.85
            let crackle = Double.random(in: -1...1) * exp(-t * 16) * 0.45
            return boom + crackle
        }

        // 6. 寒冰塔減速：晶瑩高頻冰晶掃頻
        buffers[.frostSlow] = makeBuffer(format: format, duration: 0.20) { t, dur in
            let p = t / dur
            let f1 = 1480 + 720 * p
            let f2 = 2217 - 320 * p
            let env = sin(.pi * min(1, p * 4)) * exp(-t * 12)
            return (sin(2 * .pi * f1 * t) * 0.42 + sin(2 * .pi * f2 * t) * 0.28) * env
        }

        // 7. 近戰砍擊 / 盾牌碰撞：短促金鐵交鳴
        buffers[.meleeSlash] = makeBuffer(format: format, duration: 0.095) { t, dur in
            let p = t / dur
            let clang = (sin(2 * .pi * (920 - 380 * p) * t) + 0.5 * sin(2 * .pi * 1640 * t)) * exp(-t * 38) * 0.42
            let swish = Double.random(in: -1...1) * exp(-t * 44) * 0.30
            return clang + swish
        }

        // 8. 敵軍倒下 / 掉落金幣：輕快彈跳 + 銅錢叮噹
        buffers[.enemyDefeat] = makeBuffer(format: format, duration: 0.16) { t, _ in
            let pop = sin(2 * .pi * (420 - 180 * t / 0.16) * t) * exp(-t * 32) * 0.35
            let coin = t >= 0.035
                ? sin(2 * .pi * 1567.98 * (t - 0.035)) * exp(-(t - 0.035) * 22) * 0.48
                : 0
            return pop + coin
        }

        // 9. 滾石術砸落：震撼重擊 + 烈焰轟鳴
        buffers[.skillRollingBoulder] = makeBuffer(format: format, duration: 0.46) { t, dur in
            let p = t / dur
            let rumble = sin(2 * .pi * (95 - 55 * p) * t) * exp(-t * 6.5) * 0.90
            let sub = sin(2 * .pi * 52 * t) * exp(-t * 5.5) * 0.55
            let fire = Double.random(in: -1...1) * exp(-t * 9.0) * 0.52
            return rumble + sub + fire
        }

        // 10. 召喚援軍：軍號齊鳴五度合弦 (C4 + G4 + C5)
        buffers[.skillReinforcements] = makeBuffer(format: format, duration: 0.36) { t, dur in
            let attack = min(1.0, t / 0.035)
            let decay = exp(-max(0, t - 0.10) * 6.5)
            let env = attack * decay
            let horn1 = sin(2 * .pi * 261.63 * t) + 0.4 * sin(4 * .pi * 261.63 * t)
            let horn2 = sin(2 * .pi * 392.00 * t) + 0.35 * sin(4 * .pi * 392.00 * t)
            let horn3 = t >= 0.08 ? sin(2 * .pi * 523.25 * (t - 0.08)) : 0
            return (horn1 * 0.28 + horn2 * 0.28 + horn3 * 0.32) * env
        }

        // 11. 漏怪扣血警告：緊迫戰鼓雙擊低鳴
        buffers[.gateLeakWarning] = makeBuffer(format: format, duration: 0.28) { t, _ in
            var s = 0.0
            for hit in [0.0, 0.12] where t >= hit {
                let dt = t - hit
                s += (sin(2 * .pi * (150 - 65 * min(1, dt / 0.12)) * dt) * 0.72 +
                      sin(2 * .pi * 310 * dt) * 0.25) * exp(-dt * 18)
            }
            return s
        }

        // 12. 戰役大捷：五聲凱旋號角
        buffers[.victoryFanfare] = makeBuffer(format: format, duration: 0.65) { t, _ in
            let notes: [(Double, Double)] = [
                (0.00, 523.25),
                (0.11, 659.25),
                (0.22, 783.99),
                (0.34, 1046.50)
            ]
            var sum = 0.0
            for (start, freq) in notes where t >= start {
                let dt = t - start
                let env = min(1.0, dt / 0.015) * exp(-dt * 5.2)
                sum += (sin(2 * .pi * freq * dt) + 0.25 * sin(4 * .pi * freq * dt)) * env * 0.32
            }
            return sum
        }
    }

    private func makeBuffer(
        format: AVAudioFormat,
        duration: TimeInterval,
        generator: (Double, Double) -> Double
    ) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * duration)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let sample = max(-0.95, min(0.95, generator(t, duration)))
            channelData[i] = Float(sample)
        }
        return buffer
    }
}
