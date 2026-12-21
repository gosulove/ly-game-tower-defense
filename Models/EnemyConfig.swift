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
                maxHP: 125,
                moveSpeed: 98,
                goldReward: 10,
                gateDamage: 1,
                armorReduction: 0.05,
                slowResistance: 0.0,
                meleeDamage: 13,
                meleeInterval: 1.05,
                bodyRadius: 24,
                isBoss: false
            )
        case .maskedBandit:
            return EnemyStats(
                maxHP: 98,
                moveSpeed: 160,
                goldReward: 12,
                gateDamage: 1,
                armorReduction: 0.05,
                slowResistance: 0.12,
                meleeDamage: 16,
                meleeInterval: 0.85,
                bodyRadius: 22,
                isBoss: false
            )
        case .heavyShieldFatty:
            return EnemyStats(
                maxHP: 440,
                moveSpeed: 64,
                goldReward: 18,
                gateDamage: 2,
                armorReduction: 0.32,
                slowResistance: 0.18,
                meleeDamage: 24,
                meleeInterval: 1.32,
                bodyRadius: 32,
                isBoss: false
            )
        case .woodenHorseCavalry:
            return EnemyStats(
                maxHP: 265,
                moveSpeed: 140,
                goldReward: 16,
                gateDamage: 2,
                armorReduction: 0.16,
                slowResistance: 0.22,
                meleeDamage: 22,
                meleeInterval: 0.95,
                bodyRadius: 30,
                isBoss: false
            )
        case .siegeRamBoss:
            return EnemyStats(
                maxHP: 3600,
                moveSpeed: 48,
                goldReward: 150,
                gateDamage: 5,
                armorReduction: 0.36,
                slowResistance: 0.58,
                meleeDamage: 62,
                meleeInterval: 1.45,
                bodyRadius: 50,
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
