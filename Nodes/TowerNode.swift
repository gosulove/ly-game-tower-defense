import SpriteKit
import UIKit

/// 防禦塔節點（支援箭塔／諸葛連弩、投石塔、寒冰塔、兵營與 1～3 級升級）
final class TowerNode: SKNode {
    let padSpec: TowerPadSpec
    let towerType: TowerType
    private(set) var level: Int = 1
    private(set) var stats: TowerLevelStats

    private var attackTimer: TimeInterval = 0
    private var barracksRespawnTimer: TimeInterval = 0
    private(set) var barracksSoldiers: [SoldierNode] = []

    private let spriteNode: SKSpriteNode
    private let levelBadgeLabel: SKLabelNode

    init(padSpec: TowerPadSpec, type: TowerType) {
        self.padSpec = padSpec
        self.towerType = type
        self.stats = type.stats(for: 1)

        let texture = ProceduralTextureFactory.shared.towerTexture(type: type, level: 1)
        self.spriteNode = SKSpriteNode(texture: texture)
        self.spriteNode.size = CGSize(width: 122, height: 136)

        self.levelBadgeLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        self.levelBadgeLabel.fontSize = 18
        self.levelBadgeLabel.fontColor = UIColor(red: 1.0, green: 0.88, blue: 0.30, alpha: 1)
        self.levelBadgeLabel.position = CGPoint(x: 0, y: -56)
        self.levelBadgeLabel.zPosition = 12
        self.levelBadgeLabel.text = "★"

        super.init()
        addChild(spriteNode)
        addChild(levelBadgeLabel)

        // 建造落成彈性動畫
        setScale(0.3)
        run(SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 0.14),
            SKAction.scale(to: 1.0, duration: 0.10)
        ]))
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 升級防禦塔（Lv1 -> Lv2 -> Lv3 含諸葛連弩外觀與數值切換）
    func upgrade() {
        guard level < towerType.maxLevel else { return }
        level += 1
        stats = towerType.stats(for: level)
        spriteNode.texture = ProceduralTextureFactory.shared.towerTexture(type: towerType, level: level)
        levelBadgeLabel.text = String(repeating: "★", count: level)

        // 升級閃光彈跳
        run(SKAction.sequence([
            SKAction.scale(to: 1.16, duration: 0.12),
            SKAction.scale(to: 1.0, duration: 0.12)
        ]))

        // 兵營升級時重整小盾兵數值與數量
        if towerType == .barracks {
            removeAllSoldiers()
        }
    }

    func update(
        dt: TimeInterval,
        enemies: [EnemyNode],
        sceneRoot: SKNode,
        onSpawnProjectile: (ProjectileNode) -> Void,
        onSpawnSoldier: (SoldierNode) -> Void
    ) {
        if towerType == .barracks {
            updateBarracks(dt: dt, sceneRoot: sceneRoot, onSpawnSoldier: onSpawnSoldier)
            return
        }

        attackTimer -= dt
        guard attackTimer <= 0 else { return }

        let origin = padSpec.position
        // 優先鎖定射程內最接近城門的敵軍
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

        let launchOrigin = CGPoint(x: origin.x, y: origin.y + 42)

        switch towerType {
        case .arrow:
            let isZhugeCrossbow = level >= 3
            let bolts = max(1, stats.burstCount)
            for idx in 0..<bolts {
                let delay = TimeInterval(idx) * 0.08
                let offset = CGPoint(
                    x: launchOrigin.x + CGFloat(idx - bolts / 2) * 10,
                    y: launchOrigin.y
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
            CGPoint(x: -28, y: 12),
            CGPoint(x: 28, y: -12),
            CGPoint(x: 0, y: 30)
        ]
        let offset = spreadOffsets[slotIndex % spreadOffsets.count]
        let rally = CGPoint(x: padSpec.rallyPoint.x + offset.x, y: padSpec.rallyPoint.y + offset.y)

        let soldier = SoldierNode(
            rallyPoint: rally,
            maxHP: stats.soldierHP,
            damage: stats.soldierDamage,
            isTemporaryReinforcement: false
        )
        soldier.position = padSpec.position
        barracksSoldiers.append(soldier)
        sceneRoot.addChild(soldier)
        onSpawnSoldier(soldier)

        // 若初次建造一次補齊前 2 名士兵，陣亡補兵間隔 5 秒
        barracksRespawnTimer = barracksSoldiers.count < targetCount ? 0.35 : 5.0
    }

    private func playFireRecoil() {
        spriteNode.run(SKAction.sequence([
            SKAction.scale(to: 1.07, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.10)
        ]))
    }
}
