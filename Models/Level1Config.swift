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

    /// 邏輯場景尺寸（中央 1125×2000 為原圖 bg_level1_bamboo，左右各延伸 187.5pt 出血區適配 iPad 豎屏）
    public static let sceneSize = CGSize(width: 1500, height: 2000)
    /// 原圖尺寸（1125×2000，標準 9:16）
    public static let mapArtworkSize = CGSize(width: 1125, height: 2000)
    /// 核心可玩安全區半寬（所有 8 座造塔位與行軍路線均落於 iPhone 9:19.5 可見範圍內）
    public static let safePlayableHalfWidth: CGFloat = 420

    /// 精準對齊 bg_level1_bamboo (1125×2000) 泥土山道的 S 形行軍路線
    /// 轉換公式：sx = px - 562.5, sy = 1000 - py
    public static let roadWaypoints: [CGPoint] = [
        CGPoint(x: -307.5, y: 480),   // 竹林關口出兵門洞
        CGPoint(x: -197.5, y: 395),
        CGPoint(x: -107.5, y: 325),
        CGPoint(x: 77.5,   y: 295),
        CGPoint(x: 262.5,  y: 255),
        CGPoint(x: 342.5,  y: 175),   // 上方右彎頂點
        CGPoint(x: 292.5,  y: 95),
        CGPoint(x: 182.5,  y: 45),
        CGPoint(x: 72.5,   y: 5),     // 跨溪木橋中央
        CGPoint(x: -42.5,  y: -75),
        CGPoint(x: -222.5, y: -150),
        CGPoint(x: -337.5, y: -245),
        CGPoint(x: -342.5, y: -340),  // 下方左彎頂點
        CGPoint(x: -187.5, y: -405),
        CGPoint(x: -32.5,  y: -480),
        CGPoint(x: 22.5,   y: -580),
        CGPoint(x: 122.5,  y: -660)   // 底部城門入口
    ]

    /// 木橋中央座標（供主動技能無敵軍時預設施放點）
    public static let bridgeCenter = CGPoint(x: 72.5, y: 5)

    /// 精準對齊 bg_level1_bamboo 全部可見圓形石台的造塔位（含右側小溪木橋旁最右邊緣圓盤）
    public static let towerPads: [TowerPadSpec] = [
        // 0: 上方中右圓盤 (px=585, py=608)
        TowerPadSpec(
            id: 0,
            position: CGPoint(x: 22.5, y: 392),
            rallyPoint: CGPoint(x: -2.5, y: 295)
        ),
        // 1: 左上彎內側圓盤 (px=272, py=712)
        TowerPadSpec(
            id: 1,
            position: CGPoint(x: -290.5, y: 288),
            rallyPoint: CGPoint(x: -172.5, y: 365)
        ),
        // 2: 上右彎內側圓盤 (px=726, py=822)
        TowerPadSpec(
            id: 2,
            position: CGPoint(x: 163.5, y: 178),
            rallyPoint: CGPoint(x: 317.5, y: 175)
        ),
        // 3: 右側小溪木橋旁最右邊緣圓盤 (px=974, py=975)
        TowerPadSpec(
            id: 3,
            position: CGPoint(x: 411.5, y: 25),
            rallyPoint: CGPoint(x: 262.5, y: 75)
        ),
        // 4: 溪流南岸左側圓盤 (px=360, py=1035)
        TowerPadSpec(
            id: 4,
            position: CGPoint(x: -202.5, y: -35),
            rallyPoint: CGPoint(x: -87.5, y: -95)
        ),
        // 5: 木橋正南圓盤 (px=615, py=1185)
        TowerPadSpec(
            id: 5,
            position: CGPoint(x: 52.5, y: -185),
            rallyPoint: CGPoint(x: -107.5, y: -105)
        ),
        // 6: 下方左彎內側圓盤 (px=416, py=1282)
        TowerPadSpec(
            id: 6,
            position: CGPoint(x: -146.5, y: -282),
            rallyPoint: CGPoint(x: -332.5, y: -295)
        ),
        // 7: 下方中右圓盤 (px=698, py=1412)
        TowerPadSpec(
            id: 7,
            position: CGPoint(x: 135.5, y: -412),
            rallyPoint: CGPoint(x: -47.5, y: -485)
        ),
        // 8: 底部左側最後防線圓盤 (px=386, py=1528)
        TowerPadSpec(
            id: 8,
            position: CGPoint(x: -176.5, y: -528),
            rallyPoint: CGPoint(x: -37.5, y: -500)
        )
    ]

    /// 第一關 10 波敵軍配置（大幅強化第 4～10 波密度與混編策略，需搭配兵營攔截、寒冰減速與主動技能）
    public static let waves: [WaveSpec] = [
        // Wave 1: 新手引導 - 短腿步兵
        WaveSpec(
            id: 1,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 7, interval: 1.05, startDelay: 0.4, hpScale: 1.0)
            ],
            strategistTip: "主公，點擊圓形石台建造箭塔或兵營，守住竹林關口！",
            preparationDelay: 5.0
        ),
        // Wave 2: 步兵隊列推進
        WaveSpec(
            id: 2,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 11, interval: 0.82, startDelay: 0.3, hpScale: 1.06)
            ],
            strategistTip: nil,
            preparationDelay: 6.5
        ),
        // Wave 3: 蒙面盜賊高速突襲
        WaveSpec(
            id: 3,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 6, interval: 0.85, startDelay: 0.3, hpScale: 1.12),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 8, interval: 0.58, startDelay: 3.6, hpScale: 1.05)
            ],
            strategistTip: "蒙面盜賊身手敏捷，快建寒冰塔減速或兵營攔路！",
            preparationDelay: 7.0
        ),
        // Wave 4: 雙路節奏盜賊 + 步兵壓迫
        WaveSpec(
            id: 4,
            groups: [
                WaveSpawnGroup(enemyType: .maskedBandit, count: 10, interval: 0.52, startDelay: 0.3, hpScale: 1.12),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 12, interval: 0.62, startDelay: 2.8, hpScale: 1.18),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 6, interval: 0.45, startDelay: 8.5, hpScale: 1.15)
            ],
            strategistTip: nil,
            preparationDelay: 7.0
        ),
        // Wave 5: 大盾胖兵重裝壓境
        WaveSpec(
            id: 5,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 6, interval: 1.55, startDelay: 0.4, hpScale: 1.08),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 12, interval: 0.58, startDelay: 1.6, hpScale: 1.24),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 6, interval: 0.50, startDelay: 7.2, hpScale: 1.18)
            ],
            strategistTip: "大盾胖兵血厚甲重！投石塔群傷與滾石術最能克敵！",
            preparationDelay: 7.5
        ),
        // Wave 6: 重盾開路 + 盜賊狂潮
        WaveSpec(
            id: 6,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 7, interval: 1.40, startDelay: 0.3, hpScale: 1.16),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 14, interval: 0.45, startDelay: 2.2, hpScale: 1.22),
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 3, interval: 1.25, startDelay: 8.8, hpScale: 1.20)
            ],
            strategistTip: nil,
            preparationDelay: 7.5
        ),
        // Wave 7: 木馬騎兵高速衝鋒
        WaveSpec(
            id: 7,
            groups: [
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 9, interval: 0.85, startDelay: 0.4, hpScale: 1.08),
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 12, interval: 0.52, startDelay: 2.6, hpScale: 1.30),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 5, interval: 0.72, startDelay: 8.2, hpScale: 1.16)
            ],
            strategistTip: "木馬騎兵來勢洶洶！搭配寒冰塔與「諸葛連弩」迎擊！",
            preparationDelay: 8.0
        ),
        // Wave 8: 全兵種高密度強攻
        WaveSpec(
            id: 8,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 7, interval: 1.35, startDelay: 0.3, hpScale: 1.25),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 9, interval: 0.78, startDelay: 2.0, hpScale: 1.20),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 12, interval: 0.42, startDelay: 5.8, hpScale: 1.28),
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 4, interval: 1.20, startDelay: 10.5, hpScale: 1.28)
            ],
            strategistTip: nil,
            preparationDelay: 8.0
        ),
        // Wave 9: 決戰前哨大潮
        WaveSpec(
            id: 9,
            groups: [
                WaveSpawnGroup(enemyType: .shortLegInfantry, count: 16, interval: 0.42, startDelay: 0.3, hpScale: 1.38),
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 8, interval: 1.20, startDelay: 1.8, hpScale: 1.32),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 11, interval: 0.68, startDelay: 4.8, hpScale: 1.28),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 12, interval: 0.38, startDelay: 10.0, hpScale: 1.34)
            ],
            strategistTip: nil,
            preparationDelay: 8.5
        ),
        // Wave 10: 首領 機關衝車王（BOSS）率精銳總攻
        WaveSpec(
            id: 10,
            groups: [
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 6, interval: 1.30, startDelay: 0.3, hpScale: 1.35),
                WaveSpawnGroup(enemyType: .siegeRamBoss, count: 1, interval: 1.0, startDelay: 3.4, hpScale: 1.0),
                WaveSpawnGroup(enemyType: .woodenHorseCavalry, count: 10, interval: 0.72, startDelay: 4.6, hpScale: 1.32),
                WaveSpawnGroup(enemyType: .maskedBandit, count: 14, interval: 0.40, startDelay: 8.8, hpScale: 1.35),
                WaveSpawnGroup(enemyType: .heavyShieldFatty, count: 4, interval: 1.25, startDelay: 12.2, hpScale: 1.40)
            ],
            strategistTip: "警報！「機關衝車王」親征！集火並施放滾石術與援軍！",
            preparationDelay: 9.0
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
