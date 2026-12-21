import Foundation
import CoreGraphics

/// 第一關左下角兩項主動技能
public enum ActiveSkillType: String, CaseIterable, Identifiable {
    case rollingBoulder
    case summonReinforcements

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .rollingBoulder: return "滾石術"
        case .summonReinforcements: return "召喚援軍"
        }
    }

    public var assetName: String {
        switch self {
        case .rollingBoulder: return "skill_rolling_stone"
        case .summonReinforcements: return "skill_reinforcements"
        }
    }

    public var shortDescription: String {
        switch self {
        case .rollingBoulder: return "範圍火焰巨石砸擊（165 傷害）"
        case .summonReinforcements: return "召喚 2 名小盾兵攔路 12 秒"
        }
    }

    public var cooldown: TimeInterval {
        switch self {
        case .rollingBoulder: return 25.0
        case .summonReinforcements: return 20.0
        }
    }

    public var castVoiceLine: String {
        switch self {
        case .rollingBoulder: return "滾石落陣，破敵鋒芒！"
        case .summonReinforcements: return "援軍速至，固守要道！"
        }
    }

    public static let boulderDamage: Int = 165
    public static let boulderRadius: CGFloat = 155
    public static let reinforcementCount: Int = 2
    public static let reinforcementDuration: TimeInterval = 12.0
    public static let reinforcementHP: Int = 215
    public static let reinforcementDamage: Int = 22
}
