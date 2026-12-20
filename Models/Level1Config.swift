import Foundation
import CoreGraphics

/// 固定造塔位定義（8 個圓形造塔位）
public struct TowerPadSpec: Identifiable, Equatable {
    public let id: Int
    public let position: CGPoint
    public let rallyPoint: CGPoint

    public init(id: Int, position: CGPoint, rallyPoint: CGPoint) {
        self.id = id
        self.position = position
        self.rallyPoint = rallyPoint
    }
}

/// 單一波次內的一組出兵指令
public struct WaveSpawnGroup: Equatable {
    public let enemyType: EnemyType
    public let count: Int
    public let interval: TimeInterval
    public let startDelay: TimeInterval
    public let hpScale: Double

    public init(
        enemyType: EnemyType,
        count: Int,
        interval: TimeInterval,
        startDelay: TimeInterval = 0,
        hpScale: Double = 1.0
    ) {
        self.enemyType = enemyType
        self.count = count
        self.interval = interval
        self.startDelay = startDelay
        self.hpScale = hpScale
    }
}

/// 單一波次配置
public struct WaveSpec: Identifiable, Equatable {
    public let id: Int
    public let groups: [WaveSpawnGroup]
    public let strategistTip: String?
    public let preparationDelay: TimeInterval

    public init(
        id: Int,
        groups: [WaveSpawnGroup],
        strategistTip: String? = nil,
        preparationDelay: TimeInterval = 8.0
    ) {
        self.id = id
        self.groups = groups
        self.strategistTip = strategistTip
        self.preparationDelay = preparationDelay
    }
}

/// 第一關《竹林關口》完整地圖與 10 波配置
public enum Level1Config {
    public static let levelTitle = "第一關：竹林關口"
    public static let initialLives = 20
    public static let initialGold = 200
    public static let totalWaves = 10
    public static let victoryRewardGold = 300
    public static let victoryRewardBadges = 1

    /// 邏輯場景尺寸（含左右出血區，搭配 aspectFill 適配 iPhone 9:19.5 與 iPad 3:4 豎屏）
    public static let sceneSize = CGSize(width: 1440, height: 1920)
    /// 核心可玩安全區寬度（所有路徑與 8 座造塔位皆位於 x ∈ [-380, +380]）
    public static let safePlayableHalfWidth: CGFloat = 380

    /// 左上竹林關口 → S 形山道 → 跨溪木橋 → 底部中央城門
    /// 座標原點為場景中心 (0, 0)
    public static let roadWaypoints: [CGPoint] = [
        CGPoint(x: -245, y: 515),   // 竹林關口出兵點
        CGPoint(x: -140, y: 410),
        CGPoint(x: -25,  y: 350),
        CGPoint(x: 155,  y: 325),
        CGPoint(x: 270,  y: 255),   // 上方右彎
        CGPoint(x: 265,  y: 165),
        CGPoint(x: 165,  y: 95),
        CGPoint(x: 55,   y: 35),    // 跨溪木橋北端
        CGPoint(x: -45,  y: -30),   // 跨溪木橋南端
        CGPoint(x: -185, y: -115),
        CGPoint(x: -275, y: -215),  // 下方左彎
        CGPoint(x: -245, y: -335),
        CGPoint(x: -115, y: -425),
        CGPoint(x: 35,   y: -510),
        CGPoint(x: 115,  y: -600),
        CGPoint(x: 145,  y: -690)   // 底部中央偏右城門
    ]

    /// 木橋位置與旋轉角度（供地圖與裝飾渲染使用）
    public static let bridgeCenter = CGPoint(x: 8, y: 4)
    public static let bridgeAngle: CGFloat = 0.56

    /// 沿途 8 個固定圓形造塔位（均勻覆蓋上段、右彎、橋頭、下段與城門要衝）
    public static let towerPads: [TowerPadSpec] = [
        // 0: 上方中右（監控竹林關口出兵與上段直線）
        TowerPadSpec(
            id: 0,
            position: CGPoint(x: 10, y: 465),
            rallyPoint: CGPoint(x: -25, y: 350)
        ),
        // 1: 左上彎內側（覆蓋關口下坡）
        TowerPadSpec(
            id: 1,
            position: CGPoint(x: -235, y: 290),
            rallyPoint: CGPoint(x: -125, y: 395)
        ),
        // 2: 上右彎內側（覆蓋右彎與入橋前）
        TowerPadSpec(
            id: 2,
            position: CGPoint(x: 120, y: 205),
            rallyPoint: CGPoint(x: 235, y: 205)
        ),
        // 3: 溪流南岸左側（俯瞰木橋與橋頭出口）
        TowerPadSpec(
            id: 3,
            position: CGPoint(x: -190, y: 15),
            rallyPoint: CGPoint(x: -75, y: -50)
        ),
        // 4: 溪流南岸正中（橋下核心輸出與減速要點）
        TowerPadSpec(
            id: 4,
            position: CGPoint(x: 55, y: -155),
            rallyPoint: CGPoint(x: -95, y: -65)
        ),
        // 5: 下方左彎內側（兵營攔截絕佳點）
        TowerPadSpec(
            id: 5,
            position: CGPoint(x: -115, y: -265),
            rallyPoint: CGPoint(x: -245, y: -275)
        ),
        // 6: 下方中右（城門前雙面火力）
        TowerPadSpec(
            id: 6,
            position: CGPoint(x: 115, y: -380),
            rallyPoint: CGPoint(x: -20, y: -475)
        ),
        // 7: 底部左側（最後一道防線）
        TowerPadSpec(
            id: 7,
            position: CGPoint(x: -145, y: -535),
            rallyPoint: CGPoint(x: 50, y: -530)
        )
    ]

    /// 第一關 10 波敵軍配置
    public static let waves: [WaveSpec] = [
        // Wave 1: 新手引導 - 短腿步兵
        WaveSpec(
            id: 1,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 6, interval: 1.15, startDelay: 0.5)
            ],
            strategistTip: "主公，點擊圓形石台建造箭塔或兵營，守住竹林關口！",
            preparationDelay: 5.0
        ),
        // Wave 2: 短腿步兵增援
        WaveSpec(
            id: 2,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 9, interval: 0.95, startDelay: 0.4, hpScale: 1.05)
            ],
            strategistTip: nil,
            preparationDelay: 7.0
        ),
        // Wave 3: 蒙面盜賊初登場
        WaveSpec(
            id: 3,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 5, interval: 1.0, startDelay: 0.4, hpScale: 1.1),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 6, interval: 0.72, startDelay: 4.5, hpScale: 1.0)
            ],
            strategistTip: "小心！蒙面盜賊身手敏捷，建議建造寒冰塔或兵營拖住腳步！",
            preparationDelay: 7.5
        ),
        // Wave 4: 盜賊與步兵混編
        WaveSpec(
            id: 4,
            groups: [
                WaveSpawnGroup(enemyType: .maskedBandit, count: 8, interval: 0.65, startDelay: 0.4, hpScale: 1.08),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 8, interval: 0.85, startDelay: 4.0, hpScale: 1.15)
            ],
            strategistTip: nil,
            preparationDelay: 7.5
        ),
        // Wave 5: 大盾胖兵重裝登場
        WaveSpec(
            id: 5,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 4, interval: 2.0, startDelay: 0.5, hpScale: 1.0),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 8, interval: 0.8, startDelay: 2.0, hpScale: 1.2)
            ],
            strategistTip: "敵軍派出大盾胖兵，血厚甲重！投石塔群傷與滾石術最能克敵！",
            preparationDelay: 8.0
        ),
        // Wave 6: 重盾掩護盜賊突襲
        WaveSpec(
            id: 6,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 5, interval: 1.85, startDelay: 0.5, hpScale: 1.1),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 10, interval: 0.58, startDelay: 3.5, hpScale: 1.15)
            ],
            strategistTip: nil,
            preparationDelay: 8.0
        ),
        // Wave 7: 木馬騎兵衝鋒
        WaveSpec(
            id: 7,
            groups: [
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 6, interval: 1.15, startDelay: 0.5, hpScale: 1.0),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 8, interval: 0.75, startDelay: 4.0, hpScale: 1.25)
            ],
            strategistTip: "木馬騎兵來勢洶洶！快將箭塔升級為「諸葛連弩」，連發破敵！",
            preparationDelay: 8.5
        ),
        // Wave 8: 全兵種協同強攻
        WaveSpec(
            id: 8,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 5, interval: 1.7, startDelay: 0.4, hpScale: 1.18),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 6, interval: 1.0, startDelay: 3.0, hpScale: 1.12),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 8, interval: 0.55, startDelay: 7.5, hpScale: 1.2)
            ],
            strategistTip: nil,
            preparationDelay: 8.5
        ),
        // Wave 9: 決戰前哨大潮
        WaveSpec(
            id: 9,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 12, interval: 0.55, startDelay: 0.3, hpScale: 1.3),
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 6, interval: 1.5, startDelay: 2.5, hpScale: 1.25),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 8, interval: 0.9, startDelay: 6.5, hpScale: 1.2)
            ],
            strategistTip: nil,
            preparationDelay: 9.0
        ),
        // Wave 10: 首領 機關衝車王（BOSS）決戰
        WaveSpec(
            id: 10,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 4, interval: 1.6, startDelay: 0.4, hpScale: 1.25),
                WaveSpawnGroup(enemyType: .siegeRamBoss, count: 1, interval: 1.0, startDelay: 4.0, hpScale: 1.0),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 6, interval: 1.05, startDelay: 5.5, hpScale: 1.2),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 8, interval: 0.6, startDelay: 10.0, hpScale: 1.25)
            ],
            strategistTip: "警報！首領「機關衝車王」親征竹林關口，集中火力與主動技能一舉殲滅！",
            preparationDelay: 9.5
        )
    ]

    /// 計算過關星級（1～3 星）
    public static func calculateStars(remainingLives: Int) -> Int {
        if remainingLives >= 18 {
            return 3
        } else if remainingLives >= 10 {
            return 2
        } else {
            return 1
        }
    }
}
