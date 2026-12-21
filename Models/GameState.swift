import Foundation
import CoreGraphics
import Combine

/// 戰鬥階段狀態
public enum BattlePhase: Equatable {
    case playing
    case paused
    case victory(stars: Int)
    case defeat
}

/// 選中的造塔位資訊（供 SwiftUI 建塔 / 升級 / 出售面板顯示）
public struct SelectedPadInfo: Equatable, Identifiable {
    public var id: Int { padID }
    public let padID: Int
    public let screenNormalizedPoint: CGPoint
    public let towerType: TowerType?
    public let towerLevel: Int
    public let sellRefund: Int

    public var isEmpty: Bool { towerType == nil }

    public var currentStats: TowerLevelStats? {
        guard let towerType else { return nil }
        return towerType.stats(for: towerLevel)
    }

    public var nextLevelStats: TowerLevelStats? {
        guard let towerType, towerLevel < towerType.maxLevel else { return nil }
        return towerType.stats(for: towerLevel + 1)
    }
}

/// 主公氣氛演出表情狀態
public enum GeneralMood: Equatable {
    case cheer
    case anxious
    case victory
}

/// 角色演出氣泡事件
public struct CharacterCue: Identifiable, Equatable {
    public let id = UUID()
    public let title: String
    public let message: String
    public let mood: GeneralMood
    public let isFanWave: Bool

    public init(title: String, message: String, mood: GeneralMood = .cheer, isFanWave: Bool = false) {
        self.title = title
        self.message = message
        self.mood = mood
        self.isFanWave = isFanWave
    }
}

/// 戰鬥介面與 SpriteKit 場景之間的響應式狀態橋接層
@MainActor
public final class BattleViewModel: ObservableObject {
    @Published public var lives: Int = Level1Config.initialLives
    @Published public var maxLives: Int = Level1Config.initialLives
    @Published public var gold: Int = Level1Config.initialGold
    @Published public var currentWave: Int = 1
    @Published public var totalWaves: Int = Level1Config.totalWaves
    @Published public var defeatedCount: Int = 0
    @Published public var speedMultiplier: Int = 1
    @Published public var phase: BattlePhase = .playing

    @Published public var rollingBoulderCooldown: TimeInterval = 0
    @Published public var reinforcementsCooldown: TimeInterval = 0
    @Published public var targetingSkill: ActiveSkillType?

    @Published public var selectedPad: SelectedPadInfo?
    @Published public var generalCue: CharacterCue?
    @Published public var strategistCue: CharacterCue?
    @Published public var transientBanner: String?
    @Published public var nextWaveCountdown: Int?
    @Published public var canCallNextWaveEarly: Bool = false

    private var generalDismissTask: Task<Void, Never>?
    private var strategistDismissTask: Task<Void, Never>?
    private var bannerDismissTask: Task<Void, Never>?

    public init() {}

    public func resetForNewBattle() {
        lives = Level1Config.initialLives
        maxLives = Level1Config.initialLives
        gold = Level1Config.initialGold
        currentWave = 1
        totalWaves = Level1Config.totalWaves
        defeatedCount = 0
        speedMultiplier = 1
        phase = .playing
        rollingBoulderCooldown = 0
        reinforcementsCooldown = 0
        targetingSkill = nil
        selectedPad = nil
        generalCue = nil
        strategistCue = nil
        transientBanner = nil
        nextWaveCountdown = nil
        canCallNextWaveEarly = false
    }

    public func cooldownRemaining(for skill: ActiveSkillType) -> TimeInterval {
        switch skill {
        case .rollingBoulder: return rollingBoulderCooldown
        case .summonReinforcements: return reinforcementsCooldown
        }
    }

    public func isSkillReady(_ skill: ActiveSkillType) -> Bool {
        cooldownRemaining(for: skill) <= 0.05
    }

    public func showGeneralCue(title: String, message: String, mood: GeneralMood, duration: TimeInterval = 2.5) {
        generalDismissTask?.cancel()
        generalCue = CharacterCue(title: title, message: message, mood: mood)
        generalDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.generalCue = nil
        }
    }

    public func dismissGeneralCue() {
        generalDismissTask?.cancel()
        generalCue = nil
    }

    public func showStrategistCue(message: String, isFanWave: Bool = false, duration: TimeInterval = 2.5) {
        strategistDismissTask?.cancel()
        strategistCue = CharacterCue(title: "諸葛亮", message: message, mood: .cheer, isFanWave: isFanWave)
        strategistDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.strategistCue = nil
        }
    }

    public func dismissStrategistCue() {
        strategistDismissTask?.cancel()
        strategistCue = nil
    }

    public func showBanner(_ text: String, duration: TimeInterval = 2.0) {
        bannerDismissTask?.cancel()
        transientBanner = text
        bannerDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.transientBanner = nil
        }
    }
}
