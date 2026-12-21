import Foundation
import CoreGraphics

/// 第一關 5 種敵軍兵種（對應核心元素圖鑑）
public enum EnemyType: String, CaseIterable, Codable {
    case shortLegInfantry
    case maskedBandit
    case heavyShieldFatty
    case woodenHorseCavalry
    case siegeRamBoss

    public var displayName: String {
        switch self {
        case .shortLegInfantry: return "短腿步兵"
        case .maskedBandit: return "蒙面盜賊"
        case .heavyShieldFatty: return "大盾胖兵"
        case .woodenHorseCavalry: return "木馬騎兵"
        case .siegeRamBoss: return "機關衝車王"
        }
    }

    public var assetName: String {
        switch self {
        case .shortLegInfantry: return "enemy_infantry"
        case .maskedBandit: return "enemy_thief"
        case .heavyShieldFatty: return "enemy_shield_fat"
        case .woodenHorseCavalry: return "enemy_cavalry"
        case .siegeRamBoss: return "boss_chariot"
        }
    }

    /// 原始手繪素材預設朝向（true 表示面向右側，false 表示面向左側）
    public var defaultFacesRight: Bool {
        switch self {
        case .shortLegInfantry, .heavyShieldFatty:
            return true
        case .maskedBandit, .woodenHorseCavalry, .siegeRamBoss:
            return false
        }
    }

    public var stats: EnemyStats {
        switch self {
        case .shortLegInfantry:
            return EnemyStats(
                maxHP: 75,
                moveSpeed: 96,
                goldReward: 12,
                gateDamage: 1,
                armorReduction: 0.0,
                slowResistance: 0.0,
                meleeDamage: 11,
                meleeInterval: 1.05,
                bodyRadius: 24,
                isBoss: false
            )
        case .maskedBandit:
            return EnemyStats(
                maxHP: 58,
                moveSpeed: 152,
                goldReward: 15,
                gateDamage: 1,
                armorReduction: 0.0,
                slowResistance: 0.1,
                meleeDamage: 14,
                meleeInterval: 0.85,
                bodyRadius: 22,
                isBoss: false
            )
        case .heavyShieldFatty:
            return EnemyStats(
                maxHP: 230,
                moveSpeed: 64,
                goldReward: 22,
                gateDamage: 2,
                armorReduction: 0.22,
                slowResistance: 0.15,
                meleeDamage: 20,
                meleeInterval: 1.35,
                bodyRadius: 30,
                isBoss: false
            )
        case .woodenHorseCavalry:
            return EnemyStats(
                maxHP: 140,
                moveSpeed: 132,
                goldReward: 20,
                gateDamage: 2,
                armorReduction: 0.08,
                slowResistance: 0.2,
                meleeDamage: 18,
                meleeInterval: 0.95,
                bodyRadius: 28,
                isBoss: false
            )
        case .siegeRamBoss:
            return EnemyStats(
                maxHP: 1650,
                moveSpeed: 48,
                goldReward: 120,
                gateDamage: 5,
                armorReduction: 0.28,
                slowResistance: 0.5,
                meleeDamage: 46,
                meleeInterval: 1.5,
                bodyRadius: 46,
                isBoss: true
            )
        }
    }
}

public struct EnemyStats: Equatable {
    public let maxHP: Int
    public let moveSpeed: CGFloat
    public let goldReward: Int
    public let gateDamage: Int
    public let armorReduction: Double
    public let slowResistance: CGFloat
    public let meleeDamage: Int
    public let meleeInterval: TimeInterval
    public let bodyRadius: CGFloat
    public let isBoss: Bool
}
