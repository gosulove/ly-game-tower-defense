import SpriteKit
import UIKit

/// 敵軍單位節點
/// - 短腿步兵與忍者（蒙面盜賊）：使用 SKAction.animate 播放真實 4 幀走路、待機與 3 幀攻擊序列幀（命中幀同步觸發扣血、閃白、火花與音效）
/// - 其他敵軍：保留現有高清手繪單圖 Q 版搖擺走路、腳底揚塵、近戰刀光與受擊後仰回饋
final class EnemyNode: SKNode {
    let enemyType: EnemyType
    let stats: EnemyStats
    let maxHP: Int
    private(set) var currentHP: Int
    private(set) var isDead: Bool = false
    private(set) var reachedGoal: Bool = false

    private let waypoints: [CGPoint]
    private var waypointIndex: Int = 1
    private(set) var progressDistance: CGFloat = 0

    // 減速狀態
    private var slowMultiplier: CGFloat = 1.0
    private var slowRemaining: TimeInterval = 0

    // 近戰攔截與動畫狀態
    weak var blockingSoldier: SoldierNode?
    private var meleeCooldown: TimeInterval = 0
    private var isWalkingAnimActive: Bool = false
    private var isPerformingFrameAttack: Bool = false
    private var dustTimer: TimeInterval = 0
    private var currentFacingScale: CGFloat = 1.0

    // 多幀序列幀（短腿步兵與忍者啟用，其他兵種為 nil）
    private let idleTexture: SKTexture
    private let walkTextures: [SKTexture]?
    private let attackTextures: [SKTexture]?
    private var usesSpriteSheet: Bool { walkTextures != nil && attackTextures != nil }

    // 視覺子節點
    private let flipContainer = SKNode()
    private let spriteNode: SKSpriteNode
    private let hpBarBackground: SKSpriteNode
    private let hpBarFill: SKSpriteNode
    private let frostOverlay: SKNode
    private let hpBarWidth: CGFloat

    init(type: EnemyType, waypoints: [CGPoint], hpScale: Double = 1.0) {
        self.enemyType = type
        self.stats = type.stats
        let scaledHP = max(1, Int((Double(type.stats.maxHP) * hpScale).rounded()))
        self.maxHP = scaledHP
        self.currentHP = scaledHP
        self.waypoints = waypoints

        let factory = ProceduralTextureFactory.shared
        self.idleTexture = factory.enemyIdleTexture(type: type)
        self.walkTextures = factory.enemyWalkTextures(type: type)
        self.attackTextures = factory.enemyAttackTextures(type: type)

        let initialTexture = self.walkTextures?.first ?? self.idleTexture
        self.spriteNode = SKSpriteNode(texture: initialTexture)

        if self.walkTextures != nil {
            // 短腿步兵與忍者序列幀統一為 360×360 畫布與對齊基準線
            let dim: CGFloat = (type == .maskedBandit) ? 100 : 102
            self.spriteNode.anchorPoint = CGPoint(x: 0.5, y: 0.08)
            self.spriteNode.size = CGSize(width: dim, height: dim)
        } else {
            self.spriteNode.anchorPoint = CGPoint(x: 0.5, y: 0.12)
            let maxDim: CGFloat
            switch type {
            case .shortLegInfantry, .maskedBandit:
                maxDim = 86
            case .heavyShieldFatty:
                maxDim = 102
            case .woodenHorseCavalry:
                maxDim = 104
            case .siegeRamBoss:
                maxDim = 156
            }
            self.spriteNode.size = factory.fittedSize(
                for: initialTexture,
                maxWidth: maxDim,
                maxHeight: maxDim
            )
        }

        let topY: CGFloat = self.walkTextures != nil
            ? 86
            : (self.spriteNode.size.height * 0.90 + 10)
        self.hpBarWidth = type.stats.isBoss ? 116 : 60
        self.hpBarBackground = SKSpriteNode(
            color: UIColor(white: 0.10, alpha: 0.86),
            size: CGSize(width: hpBarWidth + 4, height: type.stats.isBoss ? 12 : 9)
        )
        self.hpBarBackground.position = CGPoint(x: 0, y: topY)
        self.hpBarBackground.zPosition = 20

        self.hpBarFill = SKSpriteNode(
            color: UIColor(red: 0.28, green: 0.84, blue: 0.30, alpha: 1),
            size: CGSize(width: hpBarWidth, height: type.stats.isBoss ? 8 : 5.5)
        )
        self.hpBarFill.anchorPoint = CGPoint(x: 0.0, y: 0.5)
        self.hpBarFill.position = CGPoint(x: -hpBarWidth / 2, y: 0)
        self.hpBarFill.zPosition = 21
        self.hpBarBackground.addChild(self.hpBarFill)

        // 持續冰晶減速視覺（腳底冰環 + 浮動冰晶雪花）
        let frostContainer = SKNode()
        let ringWidth = self.walkTextures != nil ? 76 : (self.spriteNode.size.width * 0.96)
        let ring = SKShapeNode(ellipseOf: CGSize(width: ringWidth, height: 32))
        ring.position = CGPoint(x: 0, y: 6)
        ring.fillColor = UIColor(red: 0.45, green: 0.86, blue: 1.0, alpha: 0.34)
        ring.strokeColor = UIColor(red: 0.82, green: 0.97, blue: 1.0, alpha: 0.95)
        ring.lineWidth = 2.8
        ring.glowWidth = 2.0
        frostContainer.addChild(ring)

        for (offsetX, offsetY, delay) in [(-22.0, 42.0, 0.0), (22.0, 56.0, 0.35)] {
            let crystal = SKLabelNode(fontNamed: "AvenirNext-Bold")
            crystal.text = "❄"
            crystal.fontSize = 15
            crystal.fontColor = UIColor(red: 0.84, green: 0.97, blue: 1.0, alpha: 0.95)
            crystal.position = CGPoint(x: offsetX, y: offsetY)
            crystal.zPosition = 15
            crystal.run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.repeatForever(SKAction.sequence([
                    SKAction.group([
                        SKAction.moveBy(x: 0, y: 8, duration: 0.45),
                        SKAction.fadeAlpha(to: 0.45, duration: 0.45)
                    ]),
                    SKAction.group([
                        SKAction.moveBy(x: 0, y: -8, duration: 0.45),
                        SKAction.fadeAlpha(to: 1.0, duration: 0.45)
                    ])
                ]))
            ]))
            frostContainer.addChild(crystal)
        }
        frostContainer.zPosition = 10
        frostContainer.isHidden = true
        self.frostOverlay = frostContainer

        super.init()
        self.position = waypoints.first ?? .zero
        self.zPosition = 60

        flipContainer.addChild(spriteNode)
        addChild(flipContainer)
        addChild(frostOverlay)
        addChild(hpBarBackground)

        if type.stats.isBoss {
            let bossTag = SKLabelNode(fontNamed: "PingFangTC-Semibold")
            bossTag.text = "首領・機關衝車王"
            bossTag.fontSize = 21
            bossTag.fontColor = UIColor(red: 1.0, green: 0.86, blue: 0.30, alpha: 1)
            bossTag.position = CGPoint(x: 0, y: hpBarBackground.position.y + 14)
            bossTag.zPosition = 22
            addChild(bossTag)
        }

        startWalkAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(dt: TimeInterval) {
        guard !isDead && !reachedGoal else { return }

        if slowRemaining > 0 {
            slowRemaining -= dt
            if slowRemaining <= 0 {
                slowRemaining = 0
                slowMultiplier = 1.0
                frostOverlay.isHidden = true
                spriteNode.colorBlendFactor = 0
            }
        }

        // 近戰交戰狀態：面對面停在合理間距對打
        if let blocker = blockingSoldier, !blocker.isDead, blocker.parent != nil {
            stopWalkAnimation()
            let dx = blocker.position.x - position.x
            if abs(dx) > 1 {
                setFacing(movingRight: dx > 0)
            }
            meleeCooldown -= dt
            if meleeCooldown <= 0 && !isPerformingFrameAttack {
                meleeCooldown = stats.meleeInterval
                if usesSpriteSheet {
                    performFrameAttack(against: blocker)
                } else {
                    performLegacyMeleeAttack(against: blocker, facingRight: dx >= 0)
                }
            }
            return
        } else {
            blockingSoldier = nil
            if !isPerformingFrameAttack {
                startWalkAnimation()
            }
        }

        guard waypointIndex < waypoints.count else {
            reachedGoal = true
            return
        }

        let target = waypoints[waypointIndex]
        let dx = target.x - position.x
        let dy = target.y - position.y
        let distance = hypot(dx, dy)
        let effectiveSpeed = stats.moveSpeed * slowMultiplier
        let step = effectiveSpeed * CGFloat(dt)

        if abs(dx) > 1.5 {
            setFacing(movingRight: dx > 0)
        }

        if distance <= step {
            position = target
            progressDistance += distance
            waypointIndex += 1
            if waypointIndex >= waypoints.count {
                reachedGoal = true
            }
        } else if distance > 0.001 {
            position = CGPoint(
                x: position.x + (dx / distance) * step,
                y: position.y + (dy / distance) * step
            )
            progressDistance += step
        }

        // 腳底輕微揚塵小粒子
        dustTimer -= dt
        if dustTimer <= 0, let parentNode = parent {
            dustTimer = stats.isBoss ? 0.22 : (stats.moveSpeed > 130 ? 0.24 : 0.34)
            BattleEffects.spawnFootDust(
                in: parentNode,
                at: position,
                movingRight: dx >= 0,
                scale: stats.isBoss ? 1.4 : 0.95
            )
        }

        zPosition = 60 + (1000 - position.y) * 0.02
    }

    @discardableResult
    func takeDamage(
        _ rawDamage: Int,
        ignoreArmor: Bool = false,
        attackerPoint: CGPoint? = nil
    ) -> (appliedDamage: Int, killed: Bool) {
        guard !isDead else { return (0, false) }

        let mitigation = ignoreArmor ? 0.0 : stats.armorReduction
        let finalDamage = max(1, Int((Double(rawDamage) * (1.0 - mitigation)).rounded()))
        currentHP = max(0, currentHP - finalDamage)
        updateHealthBar()

        // 受擊閃白回饋
        spriteNode.removeAction(forKey: "hitFlash")
        let flash = SKAction.sequence([
            SKAction.colorize(with: .white, colorBlendFactor: 0.78, duration: 0.045),
            SKAction.colorize(
                with: slowRemaining > 0 ? UIColor(red: 0.45, green: 0.85, blue: 1.0, alpha: 1) : .white,
                colorBlendFactor: slowRemaining > 0 ? 0.38 : 0.0,
                duration: 0.10
            )
        ])
        spriteNode.run(flash, withKey: "hitFlash")

        // 受擊後仰震動
        let knockDir: CGFloat
        if let src = attackerPoint {
            knockDir = position.x >= src.x ? 1 : -1
        } else {
            knockDir = -1
        }
        let recoilDist: CGFloat = stats.isBoss ? 4.5 : 8.5
        let recoilTilt: CGFloat = stats.isBoss ? 0.04 : 0.11

        flipContainer.removeAction(forKey: "hitRecoil")
        let recoil = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: knockDir * recoilDist, y: 2, duration: 0.05),
                SKAction.rotate(toAngle: -knockDir * recoilTilt, duration: 0.05)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.10),
                SKAction.rotate(toAngle: 0, duration: 0.10)
            ])
        ])
        flipContainer.run(recoil, withKey: "hitRecoil")

        if currentHP <= 0 {
            isDead = true
            blockingSoldier?.releaseTarget(self)
            blockingSoldier = nil
            playDeathAnimation()
            return (finalDamage, true)
        }
        return (finalDamage, false)
    }

    func applySlow(factor: CGFloat, duration: TimeInterval) {
        guard !isDead else { return }
        let adjustedFactor = factor + (1.0 - factor) * stats.slowResistance
        slowMultiplier = min(slowMultiplier, max(0.32, adjustedFactor))
        slowRemaining = max(slowRemaining, duration * (1.0 - Double(stats.slowResistance) * 0.4))
        frostOverlay.isHidden = false
        spriteNode.color = UIColor(red: 0.45, green: 0.85, blue: 1.0, alpha: 1)
        spriteNode.colorBlendFactor = 0.38
    }

    private func setFacing(movingRight: Bool) {
        let shouldFlip = (movingRight != enemyType.defaultFacesRight)
        let targetScale: CGFloat = shouldFlip ? -1.0 : 1.0
        guard abs(targetScale - currentFacingScale) > 0.1 else { return }
        currentFacingScale = targetScale
        flipContainer.removeAction(forKey: "turnSmooth")
        flipContainer.run(SKAction.scaleX(to: targetScale, duration: 0.08), withKey: "turnSmooth")
    }

    // MARK: - Walk & Attack Choreography

    private func startWalkAnimation() {
        guard !isWalkingAnimActive else { return }
        isWalkingAnimActive = true

        if let frames = walkTextures {
            // 短腿步兵 / 忍者：播放真實 4 幀邁步序列幀 + 極微幅步伐彈性
            let isAgileNinja = (enemyType == .maskedBandit)
            let frameDur: TimeInterval = isAgileNinja ? 0.085 : 0.115
            let bobHeight: CGFloat = isAgileNinja ? 3.0 : 3.5

            spriteNode.removeAction(forKey: "frameAnim")
            spriteNode.zRotation = 0
            spriteNode.setScale(1.0)
            let walkAction = SKAction.animate(with: frames, timePerFrame: frameDur, resize: false, restore: false)
            spriteNode.run(SKAction.repeatForever(walkAction), withKey: "frameAnim")

            let bob = SKAction.sequence([
                SKAction.moveTo(y: bobHeight, duration: frameDur),
                SKAction.moveTo(y: 0.0, duration: frameDur)
            ])
            spriteNode.run(SKAction.repeatForever(bob), withKey: "walkCycle")
            return
        }

        // 其他敵軍保留 Q 版搖擺顛簸走路動畫
        let stepDur: TimeInterval
        let tiltAngle: CGFloat
        let hopHeight: CGFloat
        let squashY: CGFloat

        switch enemyType {
        case .maskedBandit:
            stepDur = 0.14
            tiltAngle = 0.095
            hopHeight = 7.5
            squashY = 0.92
        case .shortLegInfantry:
            stepDur = 0.17
            tiltAngle = 0.085
            hopHeight = 6.5
            squashY = 0.93
        case .woodenHorseCavalry:
            stepDur = 0.15
            tiltAngle = 0.075
            hopHeight = 9.0
            squashY = 0.94
        case .heavyShieldFatty:
            stepDur = 0.25
            tiltAngle = 0.06
            hopHeight = 4.5
            squashY = 0.94
        case .siegeRamBoss:
            stepDur = 0.23
            tiltAngle = 0.032
            hopHeight = 4.0
            squashY = 0.97
        }

        let stepLeft = SKAction.group([
            SKAction.rotate(toAngle: tiltAngle, duration: stepDur),
            SKAction.sequence([
                SKAction.moveTo(y: hopHeight, duration: stepDur * 0.5),
                SKAction.moveTo(y: 0, duration: stepDur * 0.5)
            ]),
            SKAction.sequence([
                SKAction.scaleY(to: 1.055, duration: stepDur * 0.5),
                SKAction.scaleY(to: squashY, duration: stepDur * 0.5)
            ])
        ])
        let stepRight = SKAction.group([
            SKAction.rotate(toAngle: -tiltAngle, duration: stepDur),
            SKAction.sequence([
                SKAction.moveTo(y: hopHeight, duration: stepDur * 0.5),
                SKAction.moveTo(y: 0, duration: stepDur * 0.5)
            ]),
            SKAction.sequence([
                SKAction.scaleY(to: 1.055, duration: stepDur * 0.5),
                SKAction.scaleY(to: squashY, duration: stepDur * 0.5)
            ])
        ])
        spriteNode.run(SKAction.repeatForever(SKAction.sequence([stepLeft, stepRight])), withKey: "walkCycle")
    }

    private func stopWalkAnimation() {
        guard isWalkingAnimActive else { return }
        isWalkingAnimActive = false
        spriteNode.removeAction(forKey: "walkCycle")
        spriteNode.removeAction(forKey: "frameAnim")
        if usesSpriteSheet && !isPerformingFrameAttack {
            spriteNode.texture = idleTexture
        }
        spriteNode.run(SKAction.group([
            SKAction.rotate(toAngle: 0, duration: 0.08),
            SKAction.moveTo(y: 0, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))
    }

    /// 短腿步兵（重砸）與忍者（雙刀揮砍）真實 3 幀攻擊：蓄力 (attack_1) → 命中 (attack_2 同步扣血/火花/音效) → 收招 (attack_3)
    private func performFrameAttack(against blocker: SoldierNode) {
        guard let frames = attackTextures, frames.count == 3 else { return }
        isPerformingFrameAttack = true
        spriteNode.removeAction(forKey: "frameAnim")

        let isAgileNinja = (enemyType == .maskedBandit)
        let windupDur: TimeInterval = isAgileNinja ? 0.095 : 0.13
        let strikeDur: TimeInterval = isAgileNinja ? 0.125 : 0.15
        let recoverDur: TimeInterval = isAgileNinja ? 0.105 : 0.13
        let lungeDist: CGFloat = isAgileNinja ? 17 : 14

        let dx = blocker.position.x - position.x
        let dy = blocker.position.y - position.y
        let len = max(1, hypot(dx, dy))
        let lungeX = (dx / len) * lungeDist
        let lungeY = (dy / len) * lungeDist

        let frameWindup = SKAction.animate(with: [frames[0]], timePerFrame: windupDur, resize: false, restore: false)
        let frameStrike = SKAction.animate(with: [frames[1]], timePerFrame: strikeDur, resize: false, restore: false)
        let frameRecover = SKAction.animate(with: [frames[2]], timePerFrame: recoverDur, resize: false, restore: false)

        flipContainer.removeAction(forKey: "meleeLunge")
        flipContainer.run(SKAction.sequence([
            SKAction.move(to: CGPoint(x: -lungeX * 0.28, y: -lungeY * 0.28), duration: windupDur * 0.9),
            SKAction.move(to: CGPoint(x: lungeX, y: lungeY), duration: 0.07),
            SKAction.wait(forDuration: max(0.04, strikeDur - 0.07)),
            SKAction.move(to: .zero, duration: recoverDur)
        ]), withKey: "meleeLunge")

        let strikeImpact = SKAction.run { [weak self, weak blocker] in
            guard let self, !self.isDead, let blocker, !blocker.isDead, blocker.parent != nil else { return }
            blocker.takeDamage(self.stats.meleeDamage, from: self.position)
            SoundManager.shared.play(.meleeSlash)
            if let parentNode = self.parent {
                let mid = CGPoint(
                    x: (self.position.x + blocker.position.x) * 0.5,
                    y: (self.position.y + blocker.position.y) * 0.5 + 24
                )
                BattleEffects.spawnMeleeSpark(in: parentNode, at: mid, isBlock: true)
            }
        }

        let finishAttack = SKAction.run { [weak self] in
            guard let self else { return }
            self.isPerformingFrameAttack = false
            if !self.isDead {
                if self.blockingSoldier != nil {
                    self.spriteNode.texture = self.idleTexture
                } else {
                    self.startWalkAnimation()
                }
            }
        }

        spriteNode.run(
            SKAction.sequence([
                frameWindup,
                SKAction.group([frameStrike, strikeImpact]),
                frameRecover,
                finishAttack
            ]),
            withKey: "frameAnim"
        )
    }

    private func performLegacyMeleeAttack(against blocker: SoldierNode, facingRight: Bool) {
        blocker.takeDamage(stats.meleeDamage, from: position)
        playMeleeStrikeAnimation(toward: blocker.position)
        SoundManager.shared.play(.meleeSlash)
        if let parentNode = parent {
            BattleEffects.spawnSlashArc(
                in: parentNode,
                at: position,
                facingRight: facingRight,
                isFriendly: false
            )
            let mid = CGPoint(
                x: (position.x + blocker.position.x) * 0.5,
                y: (position.y + blocker.position.y) * 0.5 + 26
            )
            BattleEffects.spawnMeleeSpark(in: parentNode, at: mid, isBlock: true)
        }
    }

    private func updateHealthBar() {
        let ratio = max(0, min(1, CGFloat(currentHP) / CGFloat(maxHP)))
        hpBarFill.size.width = hpBarWidth * ratio
        if ratio > 0.55 {
            hpBarFill.color = UIColor(red: 0.28, green: 0.84, blue: 0.30, alpha: 1)
        } else if ratio > 0.28 {
            hpBarFill.color = UIColor(red: 0.96, green: 0.76, blue: 0.20, alpha: 1)
        } else {
            hpBarFill.color = UIColor(red: 0.92, green: 0.24, blue: 0.20, alpha: 1)
        }
    }

    private func playMeleeStrikeAnimation(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        let nx = (dx / len) * 20
        let ny = (dy / len) * 20
        let leanAngle: CGFloat = dx >= 0 ? -0.17 : 0.17

        flipContainer.removeAction(forKey: "meleeLunge")
        let strike = SKAction.sequence([
            SKAction.group([
                SKAction.move(to: CGPoint(x: -nx * 0.35, y: -ny * 0.35), duration: 0.065),
                SKAction.rotate(toAngle: -leanAngle * 0.6, duration: 0.065)
            ]),
            SKAction.group([
                SKAction.move(to: CGPoint(x: nx, y: ny), duration: 0.075),
                SKAction.rotate(toAngle: leanAngle, duration: 0.075)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.13),
                SKAction.rotate(toAngle: 0, duration: 0.13)
            ])
        ])
        flipContainer.run(strike, withKey: "meleeLunge")
    }

    private func playDeathAnimation() {
        stopWalkAnimation()
        hpBarBackground.isHidden = true
        frostOverlay.isHidden = true
        run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 0.25, duration: 0.20),
                SKAction.fadeOut(withDuration: 0.20)
            ]),
            SKAction.removeFromParent()
        ]))
    }
}
