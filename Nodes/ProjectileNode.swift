import SpriteKit
import UIKit

/// 投射物類型
enum ProjectileKind {
    case arrow(isRepeatingCrossbow: Bool)
    case boulder(splashRadius: CGFloat)
    case frost(splashRadius: CGFloat, slowFactor: CGFloat, slowDuration: TimeInterval)
}

/// 投射物節點（追蹤箭矢、拋物線巨石、寒冰法球）
final class ProjectileNode: SKNode {
    let kind: ProjectileKind
    let damage: Int

    private weak var targetEnemy: EnemyNode?
    private var targetPoint: CGPoint
    private let startPoint: CGPoint
    private var elapsed: TimeInterval = 0
    private let flightDuration: TimeInterval
    private var delayRemaining: TimeInterval
    private(set) var hasImpacted: Bool = false

    private let spriteNode: SKSpriteNode

    private init(
        kind: ProjectileKind,
        from start: CGPoint,
        targetEnemy: EnemyNode?,
        targetPoint: CGPoint,
        damage: Int,
        speed: CGFloat,
        delay: TimeInterval = 0
    ) {
        self.kind = kind
        self.startPoint = start
        self.targetEnemy = targetEnemy
        self.targetPoint = targetPoint
        self.damage = damage
        self.delayRemaining = delay

        let dist = max(40, hypot(targetPoint.x - start.x, targetPoint.y - start.y))
        self.flightDuration = max(0.14, TimeInterval(dist / speed))

        let texture: SKTexture
        let size: CGSize
        switch kind {
        case .arrow(let isCrossbow):
            texture = ProceduralTextureFactory.shared.arrowTexture(isRepeatingCrossbow: isCrossbow)
            size = isCrossbow ? CGSize(width: 46, height: 14) : CGSize(width: 40, height: 13)
        case .boulder:
            texture = ProceduralTextureFactory.shared.boulderTexture(isFlaming: false)
            size = CGSize(width: 34, height: 34)
        case .frost:
            texture = ProceduralTextureFactory.shared.frostOrbTexture()
            size = CGSize(width: 32, height: 32)
        }

        self.spriteNode = SKSpriteNode(texture: texture)
        self.spriteNode.size = size

        super.init()
        self.position = start
        self.zPosition = 140
        self.isHidden = delay > 0
        addChild(spriteNode)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func makeArrow(
        from start: CGPoint,
        target: EnemyNode,
        damage: Int,
        isRepeatingCrossbow: Bool,
        delay: TimeInterval = 0
    ) -> ProjectileNode {
        ProjectileNode(
            kind: .arrow(isRepeatingCrossbow: isRepeatingCrossbow),
            from: start,
            targetEnemy: target,
            targetPoint: target.position,
            damage: damage,
            speed: isRepeatingCrossbow ? 880 : 720,
            delay: delay
        )
    }

    static func makeBoulder(
        from start: CGPoint,
        targetPoint: CGPoint,
        damage: Int,
        splashRadius: CGFloat
    ) -> ProjectileNode {
        ProjectileNode(
            kind: .boulder(splashRadius: splashRadius),
            from: start,
            targetEnemy: nil,
            targetPoint: targetPoint,
            damage: damage,
            speed: 440
        )
    }

    static func makeFrostOrb(
        from start: CGPoint,
        target: EnemyNode,
        damage: Int,
        splashRadius: CGFloat,
        slowFactor: CGFloat,
        slowDuration: TimeInterval
    ) -> ProjectileNode {
        ProjectileNode(
            kind: .frost(splashRadius: splashRadius, slowFactor: slowFactor, slowDuration: slowDuration),
            from: start,
            targetEnemy: target,
            targetPoint: target.position,
            damage: damage,
            speed: 540
        )
    }

    func update(
        dt: TimeInterval,
        enemies: [EnemyNode],
        effectsParent: SKNode,
        onEnemyDamaged: (EnemyNode, Int, Bool, Bool) -> Void
    ) {
        guard !hasImpacted else { return }

        if delayRemaining > 0 {
            delayRemaining -= dt
            if delayRemaining <= 0 {
                isHidden = false
            }
            return
        }

        // 追蹤型投射物持續更新目標點
        if let enemy = targetEnemy, !enemy.isDead, !enemy.reachedGoal {
            targetPoint = enemy.position
        }

        elapsed += dt
        let progress = min(1.0, CGFloat(elapsed / flightDuration))
        let prevPosition = position

        let linearX = startPoint.x + (targetPoint.x - startPoint.x) * progress
        let linearY = startPoint.y + (targetPoint.y - startPoint.y) * progress

        // 投石採用高拋弧線，箭矢微弧
        let arcHeight: CGFloat
        switch kind {
        case .boulder:
            arcHeight = 120 * sin(progress * .pi)
            spriteNode.zRotation += CGFloat(dt) * 8.0
        case .arrow:
            arcHeight = 22 * sin(progress * .pi)
        case .frost:
            arcHeight = 18 * sin(progress * .pi)
            spriteNode.zRotation += CGFloat(dt) * 5.0
        }

        position = CGPoint(x: linearX, y: linearY + arcHeight)

        if case .arrow = kind {
            let dx = position.x - prevPosition.x
            let dy = position.y - prevPosition.y
            if abs(dx) > 0.01 || abs(dy) > 0.01 {
                spriteNode.zRotation = atan2(dy, dx)
            }
        }

        if progress >= 1.0 {
            hasImpacted = true
            resolveImpact(enemies: enemies, effectsParent: effectsParent, onEnemyDamaged: onEnemyDamaged)
            removeFromParent()
        }
    }

    private func resolveImpact(
        enemies: [EnemyNode],
        effectsParent: SKNode,
        onEnemyDamaged: (EnemyNode, Int, Bool, Bool) -> Void
    ) {
        switch kind {
        case .arrow:
            if let enemy = targetEnemy, !enemy.isDead, !enemy.reachedGoal {
                let res = enemy.takeDamage(damage)
                onEnemyDamaged(enemy, res.appliedDamage, res.killed, false)
            } else if let nearest = enemies
                .filter({ !$0.isDead && !$0.reachedGoal })
                .first(where: { hypot($0.position.x - targetPoint.x, $0.position.y - targetPoint.y) <= 55 }) {
                let res = nearest.takeDamage(damage)
                onEnemyDamaged(nearest, res.appliedDamage, res.killed, false)
            }

        case .boulder(let splashRadius):
            SoundManager.shared.play(.catapultExplosion)
            BattleEffects.spawnExplosion(in: effectsParent, at: targetPoint, radius: splashRadius)
            for enemy in enemies where !enemy.isDead && !enemy.reachedGoal {
                let dist = hypot(enemy.position.x - targetPoint.x, enemy.position.y - targetPoint.y)
                if dist <= splashRadius + enemy.stats.bodyRadius {
                    let res = enemy.takeDamage(damage)
                    onEnemyDamaged(enemy, res.appliedDamage, res.killed, res.appliedDamage >= 80)
                }
            }

        case .frost(let splashRadius, let slowFactor, let slowDuration):
            SoundManager.shared.play(.frostSlow)
            BattleEffects.spawnFrostNova(in: effectsParent, at: targetPoint, radius: splashRadius)
            for enemy in enemies where !enemy.isDead && !enemy.reachedGoal {
                let dist = hypot(enemy.position.x - targetPoint.x, enemy.position.y - targetPoint.y)
                if dist <= splashRadius + enemy.stats.bodyRadius {
                    enemy.applySlow(factor: slowFactor, duration: slowDuration)
                    let res = enemy.takeDamage(damage, ignoreArmor: true)
                    onEnemyDamaged(enemy, res.appliedDamage, res.killed, false)
                }
            }
        }
    }
}
