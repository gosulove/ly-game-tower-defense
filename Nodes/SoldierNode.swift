import SpriteKit
import UIKit

/// 小盾兵節點（採用多幀手繪序列幀：走路 4 幀、待機呼吸、3 幀揮砍攻擊並於命中幀同步觸發傷害/火花/音效）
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
    private var isPerformingAttack: Bool = false
    private var motionState: MotionState = .idle
    private var dustTimer: TimeInterval = 0
    private var currentFacingScale: CGFloat = 1.0
    private let duelLaneOffsetY: CGFloat = CGFloat.random(in: -8...8)

    private let idleTexture: SKTexture
    private let walkTextures: [SKTexture]
    private let attackTextures: [SKTexture]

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

        let factory = ProceduralTextureFactory.shared
        self.idleTexture = factory.soldierIdleTexture()
        self.walkTextures = factory.soldierWalkTextures()
        self.attackTextures = factory.soldierAttackTextures()

        // 全序列幀已統一對齊為 360×360 畫布與相同腳底基準線，確保切換幀不變形、不跳動
        self.spriteNode = SKSpriteNode(texture: self.idleTexture)
        self.spriteNode.anchorPoint = CGPoint(x: 0.5, y: 0.08)
        self.spriteNode.size = CGSize(width: 100, height: 100)

        self.hpBarBg = SKSpriteNode(color: UIColor(white: 0.12, alpha: 0.82), size: CGSize(width: hpWidth + 4, height: 8))
        self.hpBarBg.position = CGPoint(x: 0, y: 84)
        self.hpBarBg.zPosition = 20

        self.hpBarFill = SKSpriteNode(color: UIColor(red: 0.25, green: 0.86, blue: 0.94, alpha: 1), size: CGSize(width: hpWidth, height: 5))
        self.hpBarFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        self.hpBarFill.position = CGPoint(x: -hpWidth / 2, y: 0)
        self.hpBarBg.addChild(self.hpBarFill)

        super.init()
        self.position = rallyPoint
        self.zPosition = 62

        if isTemporaryReinforcement {
            let aura = SKShapeNode(ellipseOf: CGSize(width: 68, height: 24))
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
            // 依敵軍體型拉開面對面交戰距離，避免重疊黏成一團
            let duelGap = max(62, enemy.stats.bodyRadius + 38)
            let sideSign: CGFloat = position.x <= enemy.position.x ? -1 : 1
            let engagePoint = CGPoint(
                x: enemy.position.x + sideSign * duelGap,
                y: enemy.position.y + duelLaneOffsetY
            )
            let dist = hypot(engagePoint.x - position.x, engagePoint.y - position.y)
            let facingRight = enemy.position.x >= position.x
            setFacing(movingRight: facingRight)

            if dist > 14 && !isPerformingAttack {
                setMotionState(.moving)
                moveToward(engagePoint, speed: 170, dt: dt)
            } else {
                setMotionState(.fighting)
                attackCooldown -= dt
                if attackCooldown <= 0 && !isPerformingAttack {
                    attackCooldown = attackInterval
                    performFrameAttack(against: enemy, facingRight: facingRight)
                }
            }
        } else {
            let distHome = hypot(rallyPoint.x - position.x, rallyPoint.y - position.y)
            if distHome > 6 && !isPerformingAttack {
                setMotionState(.moving)
                moveToward(rallyPoint, speed: 148, dt: dt)
            } else if !isPerformingAttack {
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
                SKAction.rotate(toAngle: -knockDir * 0.10, duration: 0.045)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.09),
                SKAction.rotate(toAngle: 0, duration: 0.09)
            ])
        ])
        flipContainer.run(blockShake, withKey: "shieldBlock")

        spriteNode.removeAction(forKey: "blockFlash")
        spriteNode.run(SKAction.sequence([
            SKAction.colorize(with: .white, colorBlendFactor: 0.70, duration: 0.045),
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

    // MARK: - Sprite Sheet Animation States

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
        spriteNode.removeAction(forKey: "frameAnim")
        spriteNode.removeAction(forKey: "motionLoop")

        switch next {
        case .idle:
            applyIdleGuardAnimation()
        case .moving:
            applyWalkFrameAnimation()
        case .fighting:
            applyCombatGuardAnimation()
        }
    }

    /// 待機狀態：切換至 soldier_idle 並保持持續呼吸起伏與輕微重心晃動
    private func applyIdleGuardAnimation() {
        spriteNode.texture = idleTexture
        let phaseOffset = Double.random(in: 0...0.28)
        let inhale = SKAction.group([
            SKAction.scaleY(to: 1.045, duration: 0.52),
            SKAction.scaleX(to: 0.98, duration: 0.52),
            SKAction.moveTo(y: 2.5, duration: 0.52),
            SKAction.rotate(toAngle: 0.028, duration: 0.52)
        ])
        inhale.timingMode = .easeInEaseOut

        let exhale = SKAction.group([
            SKAction.scaleY(to: 0.96, duration: 0.52),
            SKAction.scaleX(to: 1.02, duration: 0.52),
            SKAction.moveTo(y: 0.0, duration: 0.52),
            SKAction.rotate(toAngle: -0.028, duration: 0.52)
        ])
        exhale.timingMode = .easeInEaseOut

        spriteNode.run(
            SKAction.sequence([
                SKAction.wait(forDuration: phaseOffset),
                SKAction.repeatForever(SKAction.sequence([inhale, exhale]))
            ]),
            withKey: "motionLoop"
        )
    }

    /// 移動狀態：使用 SKAction.animate 循環播放 4 幀真實邁步動畫
    private func applyWalkFrameAnimation() {
        spriteNode.zRotation = 0
        spriteNode.setScale(1.0)
        spriteNode.position = .zero
        let walkFrames = SKAction.animate(with: walkTextures, timePerFrame: 0.11, resize: false, restore: false)
        spriteNode.run(SKAction.repeatForever(walkFrames), withKey: "frameAnim")

        // 搭配極微幅腳步上下律動增強踏地實感
        let stepBob = SKAction.sequence([
            SKAction.moveTo(y: 3.0, duration: 0.11),
            SKAction.moveTo(y: 0.0, duration: 0.11)
        ])
        spriteNode.run(SKAction.repeatForever(stepBob), withKey: "motionLoop")
    }

    /// 交戰間隔戒備姿勢（待機幀 + 輕微蓄力呼吸）
    private func applyCombatGuardAnimation() {
        spriteNode.zRotation = 0
        spriteNode.position = .zero
        if !isPerformingAttack {
            spriteNode.texture = idleTexture
        }
        let guardLoop = SKAction.repeatForever(SKAction.sequence([
            SKAction.scaleY(to: 1.035, duration: 0.28),
            SKAction.scaleY(to: 0.965, duration: 0.28)
        ]))
        spriteNode.run(guardLoop, withKey: "motionLoop")
    }

    /// 真實 3 幀攻擊演出：蓄力 (attack_1) → 揮砍命中 (attack_2 觸發傷害/火花/音效) → 收招 (attack_3)
    private func performFrameAttack(against enemy: EnemyNode, facingRight: Bool) {
        guard attackTextures.count == 3 else { return }
        isPerformingAttack = true
        spriteNode.removeAction(forKey: "frameAnim")

        let dx = enemy.position.x - position.x
        let dy = enemy.position.y - position.y
        let len = max(1, hypot(dx, dy))
        let lungeX = (dx / len) * 16
        let lungeY = (dy / len) * 16

        let frameWindup = SKAction.animate(with: [attackTextures[0]], timePerFrame: 0.11, resize: false, restore: false)
        let frameSlash  = SKAction.animate(with: [attackTextures[1]], timePerFrame: 0.14, resize: false, restore: false)
        let frameRecover = SKAction.animate(with: [attackTextures[2]], timePerFrame: 0.12, resize: false, restore: false)

        // 身體同步微幅蓄力後退 → 前傾揮砍 → 收劍歸位
        flipContainer.removeAction(forKey: "slashLunge")
        flipContainer.run(SKAction.sequence([
            SKAction.move(to: CGPoint(x: -lungeX * 0.28, y: -lungeY * 0.28), duration: 0.10),
            SKAction.move(to: CGPoint(x: lungeX, y: lungeY), duration: 0.08),
            SKAction.wait(forDuration: 0.07),
            SKAction.move(to: .zero, duration: 0.12)
        ]), withKey: "slashLunge")

        let hitTrigger = SKAction.run { [weak self, weak enemy] in
            guard let self, !self.isDead, let enemy, !enemy.isDead, !enemy.reachedGoal else { return }
            let result = enemy.takeDamage(self.attackDamage, attackerPoint: self.position)
            SoundManager.shared.play(.meleeSlash)
            if let parentNode = self.parent {
                let clashPoint = CGPoint(
                    x: (self.position.x + enemy.position.x) * 0.5,
                    y: (self.position.y + enemy.position.y) * 0.5 + 26
                )
                BattleEffects.spawnMeleeSpark(in: parentNode, at: clashPoint, isBlock: false)
            }
            self.onEnemyDamaged?(enemy, result.appliedDamage, result.killed)
            if result.killed {
                self.engagedEnemy = nil
            }
        }

        let finishAttack = SKAction.run { [weak self] in
            guard let self else { return }
            self.isPerformingAttack = false
            if !self.isDead {
                switch self.motionState {
                case .moving:
                    self.applyWalkFrameAnimation()
                case .idle, .fighting:
                    self.spriteNode.texture = self.idleTexture
                }
            }
        }

        let attackSeq = SKAction.sequence([
            frameWindup,
            SKAction.group([frameSlash, hitTrigger]),
            frameRecover,
            finishAttack
        ])
        spriteNode.run(attackSeq, withKey: "frameAnim")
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

        dustTimer -= dt
        if dustTimer <= 0, let parentNode = parent {
            dustTimer = 0.25
            BattleEffects.spawnFootDust(in: parentNode, at: position, movingRight: dx >= 0, scale: 0.85)
        }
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
