import SpriteKit
import UIKit

/// 投射物類型
enum ProjectileKind {
    case arrow(isRepeatingCrossbow: Bool)
    case boulder(splashRadius: CGFloat)
    case frost(splashRadius: CGFloat, slowFactor: CGFloat, slowDuration: TimeInterval)
}

/// 投射物節點（帶尾跡羽箭／諸葛連弩齊射、帶地面陰影旋轉拋物線巨石、寒冰雪花法球）
final class ProjectileNode: SKNode {
    let kind: ProjectileKind
    let damage: Int

    private weak var targetEnemy: EnemyNode?
    private var targetPoint: CGPoint
    private let startPoint: CGPoint
    private let totalFlightDistance: CGFloat
    private var elapsed: TimeInterval = 0
    private let flightDuration: TimeInterval
    private var delayRemaining: TimeInterval
    private(set) var hasImpacted: Bool = false

    private let spriteNode: SKSpriteNode
    private var groundShadowNode: SKShapeNode?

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

        let dist = max(45, hypot(targetPoint.x - start.x, targetPoint.y - start.y))
        self.totalFlightDistance = dist
        self.flightDuration = max(0.14, TimeInterval(dist / speed))

        let texture: SKTexture
        let size: CGSize
        switch kind {
        case .arrow(let isCrossbow):
            texture = ProceduralTextureFactory.shared.arrowTexture(isRepeatingCrossbow: isCrossbow)
            size = isCrossbow ? CGSize(width: 48, height: 15) : CGSize(width: 42, height: 13)
        case .boulder:
            texture = ProceduralTextureFactory.shared.boulderTexture(isFlaming: false)
            size = CGSize(width: 38, height: 38)
        case .frost:
            texture = ProceduralTextureFactory.shared.frostOrbTexture()
            size = CGSize(width: 34, height: 34)
        }

        self.spriteNode = SKSpriteNode(texture: texture)
        self.spriteNode.size = size

        super.init()
        self.position = start
        self.zPosition = 140
        self.isHidden = delay > 0

        // 箭矢尾跡（諸葛連弩帶金色流光尾跡，普通箭塔帶淡白破風尾跡）
        if case .arrow(let isCrossbow) = kind {
            let trail = SKShapeNode(rectOf: CGSize(width: isCrossbow ? 44 : 30, height: isCrossbow ? 5 : 3.5), cornerRadius: 2)
            trail.fillColor = isCrossbow
                ? UIColor(red: 1.0, green: 0.88, blue: 0.30, alpha: 0.65)
                : UIColor(red: 1.0, green: 0.98, blue: 0.90, alpha: 0.45)
            trail.strokeColor = .clear
            trail.position = CGPoint(x: -(size.width * 0.5 + (isCrossbow ? 18 : 12)), y: 0)
            trail.zPosition = -1
            spriteNode.addChild(trail)
        }

        // 投石巨岩：新增隨高度縮放的地面投影陰影
        if case .boulder = kind {
            let shadow = SKShapeNode(ellipseOf: CGSize(width: 38, height: 18))
            shadow.fillColor = UIColor(white: 0.0, alpha: 0.34)
            shadow.strokeColor = .clear
            shadow.zPosition = -5
            addChild(shadow)
            self.groundShadowNode = shadow
        }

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
            speed: isRepeatingCrossbow ? 880 : 740,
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
            speed: 420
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
        onEnemyDamaged: (EnemyNode, Int, Bool, Bool) -> Void,
        onCameraShake: ((CGFloat) -> Void)? = nil
    ) {
        guard !hasImpacted else { return }

        if delayRemaining > 0 {
            delayRemaining -= dt
            if delayRemaining <= 0 {
                isHidden = false
            }
            return
        }

        if let enemy = targetEnemy, !enemy.isDead, !enemy.reachedGoal {
            targetPoint = enemy.position
        }

        elapsed += dt
        let progress = min(1.0, CGFloat(elapsed / flightDuration))
        let prevVisualPoint = CGPoint(x: position.x + spriteNode.position.x, y: position.y + spriteNode.position.y)

        let linearX = startPoint.x + (targetPoint.x - startPoint.x) * progress
        let linearY = startPoint.y + (targetPoint.y - startPoint.y) * progress

        let arcHeight: CGFloat
        switch kind {
        case .boulder:
            let peak = min(210, max(125, totalFlightDistance * 0.44))
            arcHeight = peak * sin(progress * .pi)
            position = CGPoint(x: linearX, y: linearY)
            spriteNode.position = CGPoint(x: 0, y: arcHeight)
            spriteNode.zRotation += CGFloat(dt) * 9.5
            // 隨巨石高度縮放：越靠近地面陰影越大越清晰，飛到最高點時石塊略微放大、陰影縮小
            let heightFactor = sin(progress * .pi)
            spriteNode.setScale(1.0 + heightFactor * 0.28)
            groundShadowNode?.setScale(1.15 - heightFactor * 0.50)
            groundShadowNode?.alpha = 0.55 - heightFactor * 0.28

        case .arrow:
            // 短距離直線、遠距離微拋物線
            let peak = totalFlightDistance > 170 ? min(32, totalFlightDistance * 0.10) : 8
            arcHeight = peak * sin(progress * .pi)
            position = CGPoint(x: linearX, y: linearY + arcHeight)
            spriteNode.position = .zero
            let dx = position.x - prevVisualPoint.x
            let dy = position.y - prevVisualPoint.y
            if abs(dx) > 0.01 || abs(dy) > 0.01 {
                spriteNode.zRotation = atan2(dy, dx)
            }

        case .frost:
            arcHeight = 22 * sin(progress * .pi)
            position = CGPoint(x: linearX, y: linearY + arcHeight)
            spriteNode.position = .zero
            spriteNode.zRotation += CGFloat(dt) * 6.0
        }

        if progress >= 1.0 {
            hasImpacted = true
            resolveImpact(
                enemies: enemies,
                effectsParent: effectsParent,
                onEnemyDamaged: onEnemyDamaged,
                onCameraShake: onCameraShake
            )
            removeFromParent()
        }
    }

    private func resolveImpact(
        enemies: [EnemyNode],
        effectsParent: SKNode,
        onEnemyDamaged: (EnemyNode, Int, Bool, Bool) -> Void,
        onCameraShake: ((CGFloat) -> Void)?
    ) {
        switch kind {
        case .arrow(let isCrossbow):
            if let enemy = targetEnemy, !enemy.isDead, !enemy.reachedGoal {
                BattleEffects.spawnArrowImpactSpark(in: effectsParent, at: enemy.position, isGolden: isCrossbow)
                let res = enemy.takeDamage(damage)
                onEnemyDamaged(enemy, res.appliedDamage, res.killed, false)
            } else if let nearest = enemies
                .filter({ !$0.isDead && !$0.reachedGoal })
                .first(where: { hypot($0.position.x - targetPoint.x, $0.position.y - targetPoint.y) <= 55 }) {
                BattleEffects.spawnArrowImpactSpark(in: effectsParent, at: nearest.position, isGolden: isCrossbow)
                let res = nearest.takeDamage(damage)
                onEnemyDamaged(nearest, res.appliedDamage, res.killed, false)
            }

        case .boulder(let splashRadius):
            SoundManager.shared.play(.catapultExplosion)
            BattleEffects.spawnExplosion(in: effectsParent, at: targetPoint, radius: splashRadius)
            onCameraShake?(4.5)
            for enemy in enemies where !enemy.isDead && !enemy.reachedGoal {
                let dist = hypot(enemy.position.x - targetPoint.x, enemy.position.y - targetPoint.y)
                if dist <= splashRadius + enemy.stats.bodyRadius {
                    let res = enemy.takeDamage(damage)
                    onEnemyDamaged(enemy, res.appliedDamage, res.killed, res.appliedDamage >= 70)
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
