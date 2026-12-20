import SpriteKit
import UIKit

/// 小盾兵節點（兵營產出與「召喚援軍」主動技能共用）
final class SoldierNode: SKNode {
    let maxHP: Int
    private(set) var currentHP: Int
    let attackDamage: Int
    let attackInterval: TimeInterval = 0.95
    let rallyPoint: CGPoint
    let isTemporaryReinforcement: Bool
    private var lifetimeRemaining: TimeInterval?

    private(set) var isDead: Bool = false
    weak var engagedEnemy: EnemyNode?
    private var attackCooldown: TimeInterval = 0

    private let spriteNode: SKSpriteNode
    private let hpBarBg: SKSpriteNode
    private let hpBarFill: SKSpriteNode
    private let hpWidth: CGFloat = 46

    var onEnemyDamaged: ((EnemyNode, Int, Bool) -> Void)?

    init(
        rallyPoint: CGPoint,
        maxHP: Int,
        damage: Int,
        isTemporaryReinforcement: Bool,
        duration: TimeInterval? = nil
    ) {
        self.rallyPoint = rallyPoint
        self.maxHP = maxHP
        self.currentHP = maxHP
        self.attackDamage = damage
        self.isTemporaryReinforcement = isTemporaryReinforcement
        self.lifetimeRemaining = duration

        let texture = ProceduralTextureFactory.shared.soldierTexture(isReinforcement: isTemporaryReinforcement)
        self.spriteNode = SKSpriteNode(texture: texture)
        self.spriteNode.size = CGSize(width: 66, height: 70)

        self.hpBarBg = SKSpriteNode(color: UIColor(white: 0.12, alpha: 0.8), size: CGSize(width: hpWidth + 4, height: 8))
        self.hpBarBg.position = CGPoint(x: 0, y: 42)
        self.hpBarBg.zPosition = 20

        self.hpBarFill = SKSpriteNode(color: UIColor(red: 0.25, green: 0.85, blue: 0.92, alpha: 1), size: CGSize(width: hpWidth, height: 5))
        self.hpBarFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        self.hpBarFill.position = CGPoint(x: -hpWidth / 2, y: 0)
        self.hpBarBg.addChild(self.hpBarFill)

        super.init()
        self.position = rallyPoint
        self.zPosition = 62

        addChild(spriteNode)
        addChild(hpBarBg)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(dt: TimeInterval, enemies: [EnemyNode]) {
        guard !isDead else { return }

        // 限時援軍倒數
        if var remaining = lifetimeRemaining {
            remaining -= dt
            lifetimeRemaining = remaining
            if remaining <= 0 {
                expire()
                return
            }
        }

        // 若原本鎖定的敵人陣亡或脫離，清除鎖定
        if let current = engagedEnemy, current.isDead || current.reachedGoal || current.parent == nil {
            engagedEnemy = nil
        }

        // 尚未接敵時，在駐守點附近搜尋可攔截的敵軍
        if engagedEnemy == nil {
            let aggroRadius: CGFloat = 130
            if let candidate = enemies
                .filter({ !$0.isDead && !$0.reachedGoal && ($0.blockingSoldier == nil || $0.blockingSoldier === self) })
                .filter({ hypot($0.position.x - rallyPoint.x, $0.position.y - rallyPoint.y) <= aggroRadius })
                .sorted(by: { $0.progressDistance > $1.progressDistance })
                .first {
                engagedEnemy = candidate
                candidate.blockingSoldier = self
            }
        }

        // 移動向目標或返回駐守點
        if let enemy = engagedEnemy {
            let desiredOffset: CGFloat = enemy.position.x >= position.x ? -32 : 32
            let engagePoint = CGPoint(x: enemy.position.x + desiredOffset, y: enemy.position.y)
            let dist = hypot(engagePoint.x - position.x, engagePoint.y - position.y)
            spriteNode.xScale = enemy.position.x >= position.x ? 1 : -1

            if dist > 16 {
                moveToward(engagePoint, speed: 155, dt: dt)
            } else {
                attackCooldown -= dt
                if attackCooldown <= 0 {
                    attackCooldown = attackInterval
                    let result = enemy.takeDamage(attackDamage)
                    playSlashAnimation(toward: enemy.position)
                    onEnemyDamaged?(enemy, result.appliedDamage, result.killed)
                    if result.killed {
                        engagedEnemy = nil
                    }
                }
            }
        } else {
            let distHome = hypot(rallyPoint.x - position.x, rallyPoint.y - position.y)
            if distHome > 6 {
                moveToward(rallyPoint, speed: 135, dt: dt)
            }
        }

        zPosition = 60 + (960 - position.y) * 0.02
    }

    func takeDamage(_ amount: Int) {
        guard !isDead else { return }
        currentHP = max(0, currentHP - amount)
        let ratio = max(0, min(1, CGFloat(currentHP) / CGFloat(maxHP)))
        hpBarFill.size.width = hpWidth * ratio

        if currentHP <= 0 {
            die()
        }
    }

    func releaseTarget(_ enemy: EnemyNode) {
        if engagedEnemy === enemy {
            engagedEnemy = nil
        }
    }

    func forceRemove() {
        engagedEnemy?.blockingSoldier = nil
        engagedEnemy = nil
        isDead = true
        removeFromParent()
    }

    private func moveToward(_ target: CGPoint, speed: CGFloat, dt: TimeInterval) {
        let dx = target.x - position.x
        let dy = target.y - position.y
        let dist = hypot(dx, dy)
        guard dist > 0.1 else { return }
        let step = min(dist, speed * CGFloat(dt))
        position = CGPoint(x: position.x + (dx / dist) * step, y: position.y + (dy / dist) * step)
        if abs(dx) > 1 {
            spriteNode.xScale = dx >= 0 ? 1 : -1
        }
    }

    private func playSlashAnimation(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        spriteNode.run(SKAction.sequence([
            SKAction.moveBy(x: (dx / len) * 9, y: (dy / len) * 9, duration: 0.08),
            SKAction.moveBy(x: -(dx / len) * 9, y: -(dy / len) * 9, duration: 0.10)
        ]))
    }

    private func die() {
        isDead = true
        engagedEnemy?.blockingSoldier = nil
        engagedEnemy = nil
        run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.22),
            SKAction.removeFromParent()
        ]))
    }

    private func expire() {
        isDead = true
        engagedEnemy?.blockingSoldier = nil
        engagedEnemy = nil
        run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 0.5, duration: 0.25),
                SKAction.fadeOut(withDuration: 0.25)
            ]),
            SKAction.removeFromParent()
        ]))
    }
}
