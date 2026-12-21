import SpriteKit
import UIKit

/// 小盾兵節點（待機呼吸晃動、跑動揚塵、拉開間距面對面交戰、前傾揮劍刀光、盾牌格擋後仰與火花回饋）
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
    private var dustTimer: TimeInterval = 0
    private var currentFacingScale: CGFloat = 1.0
    private let duelLaneOffsetY: CGFloat = CGFloat.random(in: -8...8)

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
            let aggroRadius: CGFloat = 148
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
            // 依敵軍體型拉開合理面對面交戰間距，絕不重疊黏在一起
            let duelGap = max(58, enemy.stats.bodyRadius + 36)
            let sideSign: CGFloat = position.x <= enemy.position.x ? -1 : 1
            let engagePoint = CGPoint(
                x: enemy.position.x + sideSign * duelGap,
                y: enemy.position.y + duelLaneOffsetY
            )
            let dist = hypot(engagePoint.x - position.x, engagePoint.y - position.y)
            let facingRight = enemy.position.x >= position.x
            setFacing(movingRight: facingRight)

            if dist > 14 {
                setMotionState(.moving)
                moveToward(engagePoint, speed: 170, dt: dt)
            } else {
                setMotionState(.fighting)
                attackCooldown -= dt
                if attackCooldown <= 0 {
                    attackCooldown = attackInterval
                    let result = enemy.takeDamage(attackDamage, attackerPoint: position)
                    playSlashThrustAnimation(toward: enemy.position)
                    SoundManager.shared.play(.meleeSlash)
                    if let parentNode = parent {
                        BattleEffects.spawnSlashArc(
                            in: parentNode,
                            at: position,
                            facingRight: facingRight,
                            isFriendly: true
                        )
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
                moveToward(rallyPoint, speed: 148, dt: dt)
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

        // 盾牌格擋後仰微震 + 閃白回饋
        let knockDir: CGFloat = (attackerPoint.map { position.x >= $0.x ? 1 : -1 }) ?? -1
        flipContainer.removeAction(forKey: "shieldBlock")
        let blockShake = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: knockDir * 8, y: 1.5, duration: 0.045),
                SKAction.rotate(toAngle: -knockDir * 0.11, duration: 0.045)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.09),
                SKAction.rotate(toAngle: 0, duration: 0.09)
            ])
        ])
        flipContainer.run(blockShake, withKey: "shieldBlock")

        spriteNode.removeAction(forKey: "blockFlash")
        spriteNode.run(SKAction.sequence([
            SKAction.colorize(with: .white, colorBlendFactor: 0.68, duration: 0.045),
            SKAction.colorize(with: .white, colorBlendFactor: 0.0, duration: 0.095)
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

    private func setFacing(movingRight: Bool) {
        let targetScale: CGFloat = movingRight ? 1.0 : -1.0
        guard abs(targetScale - currentFacingScale) > 0.1 else { return }
        currentFacingScale = targetScale
        flipContainer.removeAction(forKey: "turnSmooth")
        flipContainer.run(SKAction.scaleX(to: targetScale, duration: 0.08), withKey: "turnSmooth")
    }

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

    /// 持續戒備待機呼吸動畫（scaleY 起伏 + 浮動 + 左右重心輕晃）
    private func applyIdleGuardAnimation() {
        let phaseOffset = Double.random(in: 0...0.30)
        let inhale = SKAction.group([
            SKAction.scaleY(to: 1.055, duration: 0.50),
            SKAction.scaleX(to: 0.97, duration: 0.50),
            SKAction.moveTo(y: 3.5, duration: 0.50),
            SKAction.rotate(toAngle: 0.04, duration: 0.50)
        ])
        inhale.timingMode = .easeInEaseOut

        let exhale = SKAction.group([
            SKAction.scaleY(to: 0.955, duration: 0.50),
            SKAction.scaleX(to: 1.03, duration: 0.50),
            SKAction.moveTo(y: 0.0, duration: 0.50),
            SKAction.rotate(toAngle: -0.04, duration: 0.50)
        ])
        exhale.timingMode = .easeInEaseOut

        let loop = SKAction.sequence([
            SKAction.wait(forDuration: phaseOffset),
            SKAction.repeatForever(SKAction.sequence([inhale, exhale]))
        ])
        spriteNode.run(loop, withKey: "motionLoop")
    }

    private func applyRunBounceAnimation() {
        let hop1 = SKAction.group([
            SKAction.rotate(toAngle: 0.085, duration: 0.14),
            SKAction.sequence([
                SKAction.moveTo(y: 7.0, duration: 0.07),
                SKAction.moveTo(y: 0, duration: 0.07)
            ]),
            SKAction.scaleY(to: 1.05, duration: 0.07)
        ])
        let hop2 = SKAction.group([
            SKAction.rotate(toAngle: -0.085, duration: 0.14),
            SKAction.sequence([
                SKAction.moveTo(y: 7.0, duration: 0.07),
                SKAction.moveTo(y: 0, duration: 0.07)
            ]),
            SKAction.scaleY(to: 0.95, duration: 0.07)
        ])
        spriteNode.run(SKAction.repeatForever(SKAction.sequence([hop1, hop2])), withKey: "motionLoop")
    }

    private func applyCombatReadyAnimation() {
        let t1 = SKAction.group([
            SKAction.scaleY(to: 1.045, duration: 0.26),
            SKAction.moveTo(y: 2.5, duration: 0.26),
            SKAction.rotate(toAngle: 0.03, duration: 0.26)
        ])
        let t2 = SKAction.group([
            SKAction.scaleY(to: 0.955, duration: 0.26),
            SKAction.moveTo(y: 0, duration: 0.26),
            SKAction.rotate(toAngle: -0.03, duration: 0.26)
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
            setFacing(movingRight: dx >= 0)
        }

        // 奔跑揚塵小粒子
        dustTimer -= dt
        if dustTimer <= 0, let parentNode = parent {
            dustTimer = 0.24
            BattleEffects.spawnFootDust(in: parentNode, at: position, movingRight: dx >= 0, scale: 0.85)
        }
    }

    /// 近戰蓄力後撤 -> 快速前傾突刺揮劍 -> 後坐力回正
    private func playSlashThrustAnimation(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        let nx = (dx / len) * 22
        let ny = (dy / len) * 22
        let lungeTilt: CGFloat = dx >= 0 ? -0.20 : 0.20

        flipContainer.removeAction(forKey: "slashLunge")
        let sequence = SKAction.sequence([
            SKAction.group([
                SKAction.move(to: CGPoint(x: -nx * 0.32, y: -ny * 0.32), duration: 0.06),
                SKAction.rotate(toAngle: -lungeTilt * 0.55, duration: 0.06)
            ]),
            SKAction.group([
                SKAction.move(to: CGPoint(x: nx, y: ny), duration: 0.075),
                SKAction.rotate(toAngle: lungeTilt, duration: 0.075)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.13),
                SKAction.rotate(toAngle: 0, duration: 0.13)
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
