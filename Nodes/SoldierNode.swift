import SpriteKit
import UIKit

/// 小盾兵節點（待機呼吸戒備動態、奔跑跳躍、前傾揮劍突刺、盾牌格擋微震與火花特效）
final class SoldierNode: SKNode {
    private enum MotionState {
        case idle
        case moving
        case fighting
    }

    let maxHP: Int
    private(set) var currentHP: Int
    let attackDamage: Int
    let attackInterval: TimeInterval = 0.92
    let rallyPoint: CGPoint
    let isTemporaryReinforcement: Bool
    private var lifetimeRemaining: TimeInterval?

    private(set) var isDead: Bool = false
    weak var engagedEnemy: EnemyNode?
    private var attackCooldown: TimeInterval = 0
    private var motionState: MotionState = .idle

    private let flipContainer = SKNode()
    private let spriteNode: SKSpriteNode
    private let hpBarBg: SKSpriteNode
    private let hpBarFill: SKSpriteNode
    private let hpWidth: CGFloat = 48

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
        self.spriteNode.anchorPoint = CGPoint(x: 0.5, y: 0.12)
        self.spriteNode.size = ProceduralTextureFactory.shared.fittedSize(
            for: texture,
            maxWidth: 78,
            maxHeight: 82
        )

        self.hpBarBg = SKSpriteNode(color: UIColor(white: 0.12, alpha: 0.82), size: CGSize(width: hpWidth + 4, height: 8))
        self.hpBarBg.position = CGPoint(x: 0, y: self.spriteNode.size.height * 0.90 + 8)
        self.hpBarBg.zPosition = 20

        self.hpBarFill = SKSpriteNode(color: UIColor(red: 0.25, green: 0.86, blue: 0.94, alpha: 1), size: CGSize(width: hpWidth, height: 5))
        self.hpBarFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        self.hpBarFill.position = CGPoint(x: -hpWidth / 2, y: 0)
        self.hpBarBg.addChild(self.hpBarFill)

        super.init()
        self.position = rallyPoint
        self.zPosition = 62

        if isTemporaryReinforcement {
            let aura = SKShapeNode(ellipseOf: CGSize(width: 66, height: 24))
            aura.fillColor = UIColor(red: 1.0, green: 0.84, blue: 0.25, alpha: 0.28)
            aura.strokeColor = UIColor(red: 1.0, green: 0.90, blue: 0.42, alpha: 0.95)
            aura.lineWidth = 2.4
            aura.position = CGPoint(x: 0, y: 4)
            aura.zPosition = -1
            addChild(aura)
        }

        flipContainer.addChild(spriteNode)
        addChild(flipContainer)
        addChild(hpBarBg)

        // 生成後立刻進入持續戒備呼吸待機動作
        applyIdleGuardAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(dt: TimeInterval, enemies: [EnemyNode]) {
        guard !isDead else { return }

        if var remaining = lifetimeRemaining {
            remaining -= dt
            lifetimeRemaining = remaining
            if remaining <= 0 {
                expire()
                return
            }
        }

        if let current = engagedEnemy, current.isDead || current.reachedGoal || current.parent == nil {
            engagedEnemy = nil
        }

        if engagedEnemy == nil {
            let aggroRadius: CGFloat = 140
            if let candidate = enemies
                .filter({ !$0.isDead && !$0.reachedGoal && ($0.blockingSoldier == nil || $0.blockingSoldier === self) })
                .filter({ hypot($0.position.x - rallyPoint.x, $0.position.y - rallyPoint.y) <= aggroRadius })
                .sorted(by: { $0.progressDistance > $1.progressDistance })
                .first {
                engagedEnemy = candidate
                candidate.blockingSoldier = self
            }
        }

        if let enemy = engagedEnemy {
            let desiredOffset: CGFloat = enemy.position.x >= position.x ? -34 : 34
            let engagePoint = CGPoint(x: enemy.position.x + desiredOffset, y: enemy.position.y)
            let dist = hypot(engagePoint.x - position.x, engagePoint.y - position.y)
            flipContainer.xScale = enemy.position.x >= position.x ? 1 : -1

            if dist > 16 {
                setMotionState(.moving)
                moveToward(engagePoint, speed: 162, dt: dt)
            } else {
                setMotionState(.fighting)
                attackCooldown -= dt
                if attackCooldown <= 0 {
                    attackCooldown = attackInterval
                    let result = enemy.takeDamage(attackDamage)
                    playSlashThrustAnimation(toward: enemy.position)
                    SoundManager.shared.play(.meleeSlash)
                    if let parentNode = parent {
                        let clashPoint = CGPoint(
                            x: (position.x + enemy.position.x) * 0.5,
                            y: (position.y + enemy.position.y) * 0.5 + 26
                        )
                        BattleEffects.spawnMeleeSpark(in: parentNode, at: clashPoint, isBlock: false)
                    }
                    onEnemyDamaged?(enemy, result.appliedDamage, result.killed)
                    if result.killed {
                        engagedEnemy = nil
                    }
                }
            }
        } else {
            let distHome = hypot(rallyPoint.x - position.x, rallyPoint.y - position.y)
            if distHome > 6 {
                setMotionState(.moving)
                moveToward(rallyPoint, speed: 140, dt: dt)
            } else {
                setMotionState(.idle)
            }
        }

        zPosition = 60 + (1000 - position.y) * 0.02
    }

    func takeDamage(_ amount: Int, from attackerPoint: CGPoint? = nil) {
        guard !isDead else { return }
        currentHP = max(0, currentHP - amount)
        let ratio = max(0, min(1, CGFloat(currentHP) / CGFloat(maxHP)))
        hpBarFill.size.width = hpWidth * ratio

        // 盾牌格擋微震與短暫閃光回饋
        let knockDir: CGFloat = (attackerPoint.map { $0.x >= position.x ? -1 : 1 }) ?? -1
        flipContainer.removeAction(forKey: "shieldBlock")
        let blockShake = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: knockDir * 6, y: 0, duration: 0.045),
                SKAction.rotate(toAngle: knockDir * 0.08, duration: 0.045)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.08),
                SKAction.rotate(toAngle: 0, duration: 0.08)
            ])
        ])
        flipContainer.run(blockShake, withKey: "shieldBlock")

        spriteNode.removeAction(forKey: "blockFlash")
        spriteNode.run(SKAction.sequence([
            SKAction.colorize(with: UIColor(red: 1.0, green: 0.94, blue: 0.65, alpha: 1), colorBlendFactor: 0.55, duration: 0.05),
            SKAction.colorize(with: .white, colorBlendFactor: 0.0, duration: 0.09)
        ]), withKey: "blockFlash")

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

    // MARK: - Animation States

    private func setMotionState(_ next: MotionState) {
        guard next != motionState else { return }
        motionState = next
        spriteNode.removeAction(forKey: "motionLoop")

        switch next {
        case .idle:
            applyIdleGuardAnimation()
        case .moving:
            applyRunBounceAnimation()
        case .fighting:
            applyCombatReadyAnimation()
        }
    }

    /// 待機（Idle）戒備呼吸動畫：持續呼吸起伏 + 輕微浮動 + 左右重心晃動
    private func applyIdleGuardAnimation() {
        let phaseOffset = Double.random(in: 0...0.35)
        let inhale = SKAction.group([
            SKAction.scaleY(to: 1.055, duration: 0.52),
            SKAction.scaleX(to: 0.97, duration: 0.52),
            SKAction.moveTo(y: 3.5, duration: 0.52),
            SKAction.rotate(toAngle: 0.038, duration: 0.52)
        ])
        inhale.timingMode = .easeInEaseOut

        let exhale = SKAction.group([
            SKAction.scaleY(to: 0.955, duration: 0.52),
            SKAction.scaleX(to: 1.03, duration: 0.52),
            SKAction.moveTo(y: 0.0, duration: 0.52),
            SKAction.rotate(toAngle: -0.038, duration: 0.52)
        ])
        exhale.timingMode = .easeInEaseOut

        let loop = SKAction.sequence([
            SKAction.wait(forDuration: phaseOffset),
            SKAction.repeatForever(SKAction.sequence([inhale, exhale]))
        ])
        spriteNode.run(loop, withKey: "motionLoop")
    }

    /// 奔跑接敵／歸隊小跳步動畫
    private func applyRunBounceAnimation() {
        let hop1 = SKAction.group([
            SKAction.rotate(toAngle: 0.08, duration: 0.14),
            SKAction.sequence([
                SKAction.moveTo(y: 6.5, duration: 0.07),
                SKAction.moveTo(y: 0, duration: 0.07)
            ]),
            SKAction.scaleY(to: 1.04, duration: 0.07)
        ])
        let hop2 = SKAction.group([
            SKAction.rotate(toAngle: -0.08, duration: 0.14),
            SKAction.sequence([
                SKAction.moveTo(y: 6.5, duration: 0.07),
                SKAction.moveTo(y: 0, duration: 0.07)
            ]),
            SKAction.scaleY(to: 0.96, duration: 0.07)
        ])
        spriteNode.run(SKAction.repeatForever(SKAction.sequence([hop1, hop2])), withKey: "motionLoop")
    }

    /// 接戰戒備微幅蓄力
    private func applyCombatReadyAnimation() {
        let t1 = SKAction.group([
            SKAction.scaleY(to: 1.04, duration: 0.28),
            SKAction.moveTo(y: 2, duration: 0.28),
            SKAction.rotate(toAngle: 0.02, duration: 0.28)
        ])
        let t2 = SKAction.group([
            SKAction.scaleY(to: 0.96, duration: 0.28),
            SKAction.moveTo(y: 0, duration: 0.28),
            SKAction.rotate(toAngle: -0.02, duration: 0.28)
        ])
        spriteNode.run(SKAction.repeatForever(SKAction.sequence([t1, t2])), withKey: "motionLoop")
    }

    private func moveToward(_ target: CGPoint, speed: CGFloat, dt: TimeInterval) {
        let dx = target.x - position.x
        let dy = target.y - position.y
        let dist = hypot(dx, dy)
        guard dist > 0.1 else { return }
        let step = min(dist, speed * CGFloat(dt))
        position = CGPoint(x: position.x + (dx / dist) * step, y: position.y + (dy / dist) * step)
        if abs(dx) > 1 {
            flipContainer.xScale = dx >= 0 ? 1 : -1
        }
    }

    /// 近戰前傾突刺 + 揮劍後坐力動畫
    private func playSlashThrustAnimation(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        let nx = (dx / len) * 16
        let ny = (dy / len) * 16
        let lungeTilt: CGFloat = dx >= 0 ? -0.18 : 0.18

        flipContainer.removeAction(forKey: "slashLunge")
        let sequence = SKAction.sequence([
            // 蓄力微退
            SKAction.group([
                SKAction.move(to: CGPoint(x: -nx * 0.28, y: -ny * 0.28), duration: 0.055),
                SKAction.rotate(toAngle: -lungeTilt * 0.5, duration: 0.055)
            ]),
            // 迅捷前傾突刺
            SKAction.group([
                SKAction.move(to: CGPoint(x: nx, y: ny), duration: 0.075),
                SKAction.rotate(toAngle: lungeTilt, duration: 0.075)
            ]),
            // 後坐力收劍回正
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.12),
                SKAction.rotate(toAngle: 0, duration: 0.12)
            ])
        ])
        flipContainer.run(sequence, withKey: "slashLunge")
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
