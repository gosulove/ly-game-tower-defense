import Foundation
import CoreGraphics

/// 第一關 4 種基礎防禦塔類型
public enum TowerType: String, CaseIterable, Identifiable, Codable {
    case arrow
    case catapult
    case frost
    case barracks

    public var id: String { rawValue }

    public var baseName: String {
        switch self {
        case .arrow: return "箭塔"
        case .catapult: return "投石塔"
        case .frost: return "寒冰塔"
        case .barracks: return "兵營"
        }
    }

    public var roleDescription: String {
        switch self {
        case .arrow: return "單體速射"
        case .catapult: return "範圍群傷"
        case .frost: return "控制減速"
        case .barracks: return "地面攔截"
        }
    }

    public var buildCost: Int {
        switch self {
        case .arrow: return 70
        case .catapult: return 100
        case .frost: return 90
        case .barracks: return 80
        }
    }

    public var maxLevel: Int { 3 }

    public func assetName(for level: Int) -> String {
        switch self {
        case .arrow:
            return level >= 3 ? "tower_crossbow" : "tower_arrow"
        case .catapult:
            return "tower_catapult"
        case .frost:
            return "tower_ice"
        case .barracks:
            return "tower_barracks"
        }
    }

    public func stats(for level: Int) -> TowerLevelStats {
        let clamped = max(1, min(maxLevel, level))
        switch self {
        case .arrow:
            switch clamped {
            case 1:
                return TowerLevelStats(
                    level: 1,
                    displayName: "箭塔",
                    upgradeCost: 90,
                    damage: 25,
                    attackInterval: 0.72,
                    range: 250,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            case 2:
                return TowerLevelStats(
                    level: 2,
                    displayName: "強弓箭塔",
                    upgradeCost: 130,
                    damage: 38,
                    attackInterval: 0.58,
                    range: 280,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            default:
                return TowerLevelStats(
                    level: 3,
                    displayName: "諸葛連弩",
                    upgradeCost: nil,
                    damage: 28,
                    attackInterval: 0.55,
                    range: 315,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 3,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            }

        case .catapult:
            switch clamped {
            case 1:
                return TowerLevelStats(
                    level: 1,
                    displayName: "投石塔",
                    upgradeCost: 110,
                    damage: 58,
                    attackInterval: 2.15,
                    range: 270,
                    splashRadius: 95,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            case 2:
                return TowerLevelStats(
                    level: 2,
                    displayName: "重型投石機",
                    upgradeCost: 150,
                    damage: 88,
                    attackInterval: 1.95,
                    range: 295,
                    splashRadius: 115,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            default:
                return TowerLevelStats(
                    level: 3,
                    displayName: "霹靂投石車",
                    upgradeCost: nil,
                    damage: 125,
                    attackInterval: 1.80,
                    range: 325,
                    splashRadius: 135,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            }

        case .frost:
            switch clamped {
            case 1:
                return TowerLevelStats(
                    level: 1,
                    displayName: "寒冰塔",
                    upgradeCost: 100,
                    damage: 16,
                    attackInterval: 1.35,
                    range: 225,
                    splashRadius: 110,
                    slowFactor: 0.58,
                    slowDuration: 2.4,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            case 2:
                return TowerLevelStats(
                    level: 2,
                    displayName: "霜雪法陣",
                    upgradeCost: 140,
                    damage: 26,
                    attackInterval: 1.20,
                    range: 250,
                    splashRadius: 130,
                    slowFactor: 0.48,
                    slowDuration: 2.8,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            default:
                return TowerLevelStats(
                    level: 3,
                    displayName: "玄冰寶塔",
                    upgradeCost: nil,
                    damage: 38,
                    attackInterval: 1.08,
                    range: 280,
                    splashRadius: 155,
                    slowFactor: 0.38,
                    slowDuration: 3.2,
                    burstCount: 1,
                    soldierCount: 0,
                    soldierHP: 0,
                    soldierDamage: 0
                )
            }

        case .barracks:
            switch clamped {
            case 1:
                return TowerLevelStats(
                    level: 1,
                    displayName: "兵營",
                    upgradeCost: 90,
                    damage: 0,
                    attackInterval: 1.0,
                    range: 195,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 0,
                    soldierCount: 2,
                    soldierHP: 115,
                    soldierDamage: 14
                )
            case 2:
                return TowerLevelStats(
                    level: 2,
                    displayName: "精銳兵營",
                    upgradeCost: 130,
                    damage: 0,
                    attackInterval: 0.9,
                    range: 215,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 0,
                    soldierCount: 2,
                    soldierHP: 170,
                    soldierDamage: 22
                )
            default:
                return TowerLevelStats(
                    level: 3,
                    displayName: "鐵衛營",
                    upgradeCost: nil,
                    damage: 0,
                    attackInterval: 0.85,
                    range: 235,
                    splashRadius: 0,
                    slowFactor: 1.0,
                    slowDuration: 0,
                    burstCount: 0,
                    soldierCount: 3,
                    soldierHP: 230,
                    soldierDamage: 30
                )
            }
        }
    }

    /// 計算升至指定等級的累計投入金幣
    public func totalInvestedGold(at level: Int) -> Int {
        var total = buildCost
        if level >= 2, let cost2 = stats(for: 1).upgradeCost {
            total += cost2
        }
        if level >= 3, let cost3 = stats(for: 2).upgradeCost {
            total += cost3
        }
        return total
    }

    /// 出售返還 70% 總投入金幣
    public func sellRefund(at level: Int) -> Int {
        Int((Double(totalInvestedGold(at: level)) * 0.7).rounded())
    }
}

public struct TowerLevelStats: Equatable {
    public let level: Int
    public let displayName: String
    public let upgradeCost: Int?
    public let damage: Int
    public let attackInterval: TimeInterval
    public let range: CGFloat
    public let splashRadius: CGFloat
    public let slowFactor: CGFloat
    public let slowDuration: TimeInterval
    public let burstCount: Int
    public let soldierCount: Int
    public let soldierHP: Int
    public let soldierDamage: Int

    public var isMaxLevel: Bool { upgradeCost == nil }
}
