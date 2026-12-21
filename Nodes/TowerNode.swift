import SpriteKit
import UIKit

/// 防禦塔節點（全面採用高清透明手繪素材：tower_arrow、tower_crossbow、tower_catapult、tower_ice、tower_barracks）
final class TowerNode: SKNode {
    let padSpec: TowerPadSpec
    let towerType: TowerType
    private(set) var level: Int = 1
    private(set) var stats: TowerLevelStats

    private var attackTimer: TimeInterval = 0
    private var barracksRespawnTimer: TimeInterval = 0
    private(set) var barracksSoldiers: [SoldierNode] = []

    private let spriteNode: SKSpriteNode
    private let levelBadgeNode: SKNode
    private let levelBadgeLabel: SKLabelNode

    init(padSpec: TowerPadSpec, type: TowerType) {
        self.padSpec = padSpec
        self.towerType = type
        self.stats = type.stats(for: 1)

        let texture = ProceduralTextureFactory.shared.towerTexture(type: type, level: 1)
        self.spriteNode = SKSpriteNode(texture: texture)
        self.spriteNode.anchorPoint = CGPoint(x: 0.5, y: 0.14)
        self.spriteNode.size = Self.targetSize(for: type, level: 1, texture: texture)

        self.levelBadgeNode = SKNode()
        self.levelBadgeNode.position = CGPoint(x: 0, y: -26)
        self.levelBadgeNode.zPosition = 16

        let badgePill = SKShapeNode(rectOf: CGSize(width: 58, height: 22), cornerRadius: 11)
        badgePill.fillColor = UIColor(red: 0.28, green: 0.16, blue: 0.08, alpha: 0.82)
        badgePill.strokeColor = UIColor(red: 0.98, green: 0.82, blue: 0.30, alpha: 0.9)
        badgePill.lineWidth = 1.8
        self.levelBadgeNode.addChild(badgePill)

        self.levelBadgeLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        self.levelBadgeLabel.fontSize = 15
        self.levelBadgeLabel.fontColor = UIColor(red: 1.0, green: 0.88, blue: 0.30, alpha: 1)
        self.levelBadgeLabel.verticalAlignmentMode = .center
        self.levelBadgeLabel.text = "★"
        self.levelBadgeNode.addChild(self.levelBadgeLabel)

        super.init()
        addChild(spriteNode)
        addChild(levelBadgeNode)

        // 建造落成彈性動畫
        setScale(0.35)
        run(SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 0.14),
            SKAction.scale(to: 1.0, duration: 0.10)
        ]))
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private static func targetSize(for type: TowerType, level: Int, texture: SKTexture) -> CGSize {
        let levelBoost: CGFloat = level == 1 ? 1.0 : (level == 2 ? 1.06 : 1.12)
        let baseMaxW: CGFloat
        let baseMaxH: CGFloat
        switch type {
        case .arrow:
            baseMaxW = level >= 3 ? 164 : 148
            baseMaxH = level >= 3 ? 164 : 182
        case .catapult:
            baseMaxW = 166
            baseMaxH = 166
        case .frost:
            baseMaxW = 164
            baseMaxH = 176
        case .barracks:
            baseMaxW = 174
            baseMaxH = 148
        }
        return ProceduralTextureFactory.shared.fittedSize(
            for: texture,
            maxWidth: baseMaxW * levelBoost,
            maxHeight: baseMaxH * levelBoost
        )
    }

    /// 升級防禦塔（Lv1 -> Lv2 -> Lv3 箭塔切換為諸葛連弩高清貼圖）
    func upgrade() {
        guard level < towerType.maxLevel else { return }
        level += 1
        stats = towerType.stats(for: level)
        let nextTexture = ProceduralTextureFactory.shared.towerTexture(type: towerType, level: level)
        spriteNode.texture = nextTexture
        spriteNode.size = Self.targetSize(for: towerType, level: level, texture: nextTexture)
        levelBadgeLabel.text = String(repeating: "★", count: level)

        // 升級閃光彈跳
        run(SKAction.sequence([
            SKAction.scale(to: 1.16, duration: 0.12),
            SKAction.scale(to: 1.0, duration: 0.12)
        ]))

        if towerType == .barracks {
            removeAllSoldiers()
        }
    }

    func update(
        dt: TimeInterval,
        enemies: [EnemyNode],
        sceneRoot: SKNode,
        effectsParent: SKNode,
        onSpawnProjectile: (ProjectileNode) -> Void,
        onSpawnSoldier: (SoldierNode) -> Void
    ) {
        if towerType == .barracks {
            updateBarracks(dt: dt, sceneRoot: sceneRoot, effectsParent: effectsParent, onSpawnSoldier: onSpawnSoldier)
            return
        }

        attackTimer -= dt
        guard attackTimer <= 0 else { return }

        let origin = padSpec.position
        let candidates = enemies.filter { enemy in
            guard !enemy.isDead && !enemy.reachedGoal else { return false }
            let dist = hypot(enemy.position.x - origin.x, enemy.position.y - origin.y)
            return dist <= stats.range
        }

        guard let target = candidates.max(by: { $0.progressDistance < $1.progressDistance }) else {
            return
        }

        attackTimer = stats.attackInterval
        playFireRecoil()

        let launchOrigin = CGPoint(x: origin.x, y: origin.y + 68)

        switch towerType {
        case .arrow:
            SoundManager.shared.play(.arrowShoot)
            let isZhugeCrossbow = level >= 3
            BattleEffects.spawnMuzzleFlash(in: effectsParent, at: launchOrigin, isCrossbow: isZhugeCrossbow)
            let bolts = max(1, stats.burstCount)
            for idx in 0..<bolts {
                let delay = TimeInterval(idx) * 0.065
                let spread = CGFloat(idx - bolts / 2)
                let offset = CGPoint(
                    x: launchOrigin.x + spread * 14,
                    y: launchOrigin.y + abs(spread) * -5
                )
                let proj = ProjectileNode.makeArrow(
                    from: offset,
                    target: target,
                    damage: stats.damage,
                    isRepeatingCrossbow: isZhugeCrossbow,
                    delay: delay
                )
                onSpawnProjectile(proj)
            }

        case .catapult:
            let proj = ProjectileNode.makeBoulder(
                from: launchOrigin,
                targetPoint: target.position,
                damage: stats.damage,
                splashRadius: stats.splashRadius
            )
            onSpawnProjectile(proj)

        case .frost:
            BattleEffects.spawnTowerFrostPulse(
                in: effectsParent,
                at: CGPoint(x: origin.x, y: origin.y + 38),
                radius: stats.range
            )
            let proj = ProjectileNode.makeFrostOrb(
                from: launchOrigin,
                target: target,
                damage: stats.damage,
                splashRadius: stats.splashRadius,
                slowFactor: stats.slowFactor,
                slowDuration: stats.slowDuration
            )
            onSpawnProjectile(proj)

        case .barracks:
            break
        }
    }

    func removeAllSoldiers() {
        for soldier in barracksSoldiers {
            soldier.forceRemove()
        }
        barracksSoldiers.removeAll()
    }

    private func updateBarracks(
        dt: TimeInterval,
        sceneRoot: SKNode,
        effectsParent: SKNode,
        onSpawnSoldier: (SoldierNode) -> Void
    ) {
        barracksSoldiers.removeAll { $0.isDead || $0.parent == nil }

        let targetCount = stats.soldierCount
        guard barracksSoldiers.count < targetCount else {
            barracksRespawnTimer = 0
            return
        }

        barracksRespawnTimer -= dt
        guard barracksRespawnTimer <= 0 else { return }

        let slotIndex = barracksSoldiers.count
        let spreadOffsets: [CGPoint] = [
            CGPoint(x: -30, y: 12),
            CGPoint(x: 30, y: -12),
            CGPoint(x: 0, y: 32)
        ]
        let offset = spreadOffsets[slotIndex % spreadOffsets.count]
        let rally = CGPoint(x: padSpec.rallyPoint.x + offset.x, y: padSpec.rallyPoint.y + offset.y)

        let soldier = SoldierNode(
            rallyPoint: rally,
            maxHP: stats.soldierHP,
            damage: stats.soldierDamage,
            isTemporaryReinforcement: false
        )
        soldier.position = CGPoint(x: padSpec.position.x, y: padSpec.position.y - 8)
        barracksSoldiers.append(soldier)
        sceneRoot.addChild(soldier)
        onSpawnSoldier(soldier)

        // 兵營開門微震與揚塵出兵演出
        BattleEffects.spawnBarracksDeployDust(in: effectsParent, at: padSpec.position)
        playFireRecoil()

        barracksRespawnTimer = barracksSoldiers.count < targetCount ? 0.45 : 5.5
    }

    /// 依防禦塔類型呈現蓄力／回彈／冰霜脈衝／兵營開門微震動畫
    private func playFireRecoil() {
        spriteNode.removeAction(forKey: "fireAnim")
        let action: SKAction
        switch towerType {
        case .arrow:
            action = SKAction.sequence([
                SKAction.group([
                    SKAction.scaleX(to: 1.07, duration: 0.05),
                    SKAction.scaleY(to: 0.92, duration: 0.05)
                ]),
                SKAction.group([
                    SKAction.scaleX(to: 0.98, duration: 0.07),
                    SKAction.scaleY(to: 1.05, duration: 0.07)
                ]),
                SKAction.scale(to: 1.0, duration: 0.08)
            ])
        case .catapult:
            action = SKAction.sequence([
                SKAction.group([
                    SKAction.scaleX(to: 1.11, duration: 0.08),
                    SKAction.scaleY(to: 0.87, duration: 0.08)
                ]),
                SKAction.group([
                    SKAction.scaleX(to: 0.94, duration: 0.09),
                    SKAction.scaleY(to: 1.12, duration: 0.09)
                ]),
                SKAction.scale(to: 1.0, duration: 0.12)
            ])
        case .frost:
            action = SKAction.sequence([
                SKAction.group([
                    SKAction.scale(to: 1.09, duration: 0.09),
                    SKAction.colorize(with: UIColor(red: 0.58, green: 0.92, blue: 1.0, alpha: 1), colorBlendFactor: 0.45, duration: 0.09)
                ]),
                SKAction.group([
                    SKAction.scale(to: 1.0, duration: 0.15),
                    SKAction.colorize(with: .white, colorBlendFactor: 0.0, duration: 0.15)
                ])
            ])
        case .barracks:
            action = SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: -3, y: 0, duration: 0.045),
                    SKAction.scaleY(to: 1.06, duration: 0.045)
                ]),
                SKAction.group([
                    SKAction.moveBy(x: 6, y: 0, duration: 0.05),
                    SKAction.scaleY(to: 0.97, duration: 0.05)
                ]),
                SKAction.group([
                    SKAction.move(to: .zero, duration: 0.06),
                    SKAction.scaleY(to: 1.0, duration: 0.06)
                ])
            ])
        }
        spriteNode.run(action, withKey: "fireAnim")
    }
}
