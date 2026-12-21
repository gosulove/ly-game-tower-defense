import SpriteKit
import UIKit

/// 敵軍單位節點（Q 版搖擺走路動畫、水平翻轉、受擊閃白微震、近戰前傾攻擊與火花特效）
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

    // 近戰攔截狀態（與小盾兵交戰時停下對打）
    weak var blockingSoldier: SoldierNode?
    private var meleeCooldown: TimeInterval = 0
    private var isWalkingAnimActive: Bool = false

    // 視覺子節點（以 flipContainer 負責左右翻轉，spriteNode 獨立負責搖擺與伸縮動畫，互不干擾）
    private let flipContainer = SKNode()
    private let spriteNode: SKSpriteNode
    private let hpBarBackground: SKSpriteNode
    private let hpBarFill: SKSpriteNode
    private let frostOverlay: SKShapeNode
    private let hpBarWidth: CGFloat

    init(type: EnemyType, waypoints: [CGPoint], hpScale: Double = 1.0) {
        self.enemyType = type
        self.stats = type.stats
        let scaledHP = max(1, Int((Double(type.stats.maxHP) * hpScale).rounded()))
        self.maxHP = scaledHP
        self.currentHP = scaledHP
        self.waypoints = waypoints

        let texture = ProceduralTextureFactory.shared.enemyTexture(type: type)
        self.spriteNode = SKSpriteNode(texture: texture)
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
        self.spriteNode.size = ProceduralTextureFactory.shared.fittedSize(
            for: texture,
            maxWidth: maxDim,
            maxHeight: maxDim
        )

        let topY = self.spriteNode.size.height * 0.90 + 10
        self.hpBarWidth = type.stats.isBoss ? 114 : 60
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

        self.frostOverlay = SKShapeNode(ellipseOf: CGSize(width: self.spriteNode.size.width * 0.95, height: 34))
        self.frostOverlay.position = CGPoint(x: 0, y: 6)
        self.frostOverlay.fillColor = UIColor(red: 0.48, green: 0.88, blue: 1.0, alpha: 0.32)
        self.frostOverlay.strokeColor = UIColor(red: 0.78, green: 0.96, blue: 1.0, alpha: 0.9)
        self.frostOverlay.lineWidth = 2.5
        self.frostOverlay.zPosition = -1
        self.frostOverlay.isHidden = true

        super.init()
        self.position = waypoints.first ?? .zero
        self.zPosition = 60

        flipContainer.addChild(spriteNode)
        addChild(frostOverlay)
        addChild(flipContainer)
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

        // 近戰交戰狀態：面向小盾兵並施展前傾攻擊
        if let blocker = blockingSoldier, !blocker.isDead, blocker.parent != nil {
            stopWalkAnimation()
            let dx = blocker.position.x - position.x
            if abs(dx) > 1 {
                setFacing(movingRight: dx > 0)
            }
            meleeCooldown -= dt
            if meleeCooldown <= 0 {
                meleeCooldown = stats.meleeInterval
                blocker.takeDamage(stats.meleeDamage, from: position)
                playMeleeStrikeAnimation(toward: blocker.position)
                if let parentNode = parent {
                    let mid = CGPoint(
                        x: (position.x + blocker.position.x) * 0.5,
                        y: (position.y + blocker.position.y) * 0.5 + 24
                    )
                    BattleEffects.spawnMeleeSpark(in: parentNode, at: mid, isBlock: true)
                }
            }
            return
        } else {
            blockingSoldier = nil
            startWalkAnimation()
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

        zPosition = 60 + (1000 - position.y) * 0.02
    }

    @discardableResult
    func takeDamage(_ rawDamage: Int, ignoreArmor: Bool = false) -> (appliedDamage: Int, killed: Bool) {
        guard !isDead else { return (0, false) }

        let mitigation = ignoreArmor ? 0.0 : stats.armorReduction
        let finalDamage = max(1, Int((Double(rawDamage) * (1.0 - mitigation)).rounded()))
        currentHP = max(0, currentHP - finalDamage)
        updateHealthBar()

        // 受擊閃白 + 微震回饋
        spriteNode.removeAction(forKey: "hitFlash")
        let flash = SKAction.sequence([
            SKAction.colorize(with: .white, colorBlendFactor: 0.72, duration: 0.045),
            SKAction.colorize(
                with: slowRemaining > 0 ? UIColor(red: 0.45, green: 0.85, blue: 1.0, alpha: 1) : .white,
                colorBlendFactor: slowRemaining > 0 ? 0.35 : 0.0,
                duration: 0.09
            )
        ])
        spriteNode.run(flash, withKey: "hitFlash")

        flipContainer.removeAction(forKey: "hitShake")
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -4, y: 0, duration: 0.03),
            SKAction.moveBy(x: 8, y: 0, duration: 0.035),
            SKAction.move(to: .zero, duration: 0.035)
        ])
        flipContainer.run(shake, withKey: "hitShake")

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
        spriteNode.colorBlendFactor = 0.35
    }

    private func setFacing(movingRight: Bool) {
        let shouldFlip = (movingRight != enemyType.defaultFacesRight)
        flipContainer.xScale = shouldFlip ? -1 : 1
    }

    /// Q 版搖擺走路動畫：左右傾擺 + 上下彈跳 + 輕微壓縮伸展
    private func startWalkAnimation() {
        guard !isWalkingAnimActive else { return }
        isWalkingAnimActive = true

        let stepDur: TimeInterval
        let tiltAngle: CGFloat
        let hopHeight: CGFloat
        let squashY: CGFloat

        switch enemyType {
        case .maskedBandit:
            stepDur = 0.14
            tiltAngle = 0.09
            hopHeight = 7
            squashY = 0.93
        case .shortLegInfantry:
            stepDur = 0.17
            tiltAngle = 0.08
            hopHeight = 6
            squashY = 0.94
        case .woodenHorseCavalry:
            stepDur = 0.16
            tiltAngle = 0.07
            hopHeight = 8
            squashY = 0.95
        case .heavyShieldFatty:
            stepDur = 0.25
            tiltAngle = 0.055
            hopHeight = 4
            squashY = 0.95
        case .siegeRamBoss:
            stepDur = 0.24
            tiltAngle = 0.03
            hopHeight = 3.5
            squashY = 0.97
        }

        let stepLeft = SKAction.group([
            SKAction.rotate(toAngle: tiltAngle, duration: stepDur),
            SKAction.sequence([
                SKAction.moveTo(y: hopHeight, duration: stepDur * 0.5),
                SKAction.moveTo(y: 0, duration: stepDur * 0.5)
            ]),
            SKAction.sequence([
                SKAction.scaleY(to: 1.05, duration: stepDur * 0.5),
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
                SKAction.scaleY(to: 1.05, duration: stepDur * 0.5),
                SKAction.scaleY(to: squashY, duration: stepDur * 0.5)
            ])
        ])
        spriteNode.run(SKAction.repeatForever(SKAction.sequence([stepLeft, stepRight])), withKey: "walkCycle")
    }

    private func stopWalkAnimation() {
        guard isWalkingAnimActive else { return }
        isWalkingAnimActive = false
        spriteNode.removeAction(forKey: "walkCycle")
        spriteNode.run(SKAction.group([
            SKAction.rotate(toAngle: 0, duration: 0.08),
            SKAction.moveTo(y: 0, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))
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

    /// 近戰對打前傾突擊動作
    private func playMeleeStrikeAnimation(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        let nx = (dx / len) * 14
        let ny = (dy / len) * 14
        let leanAngle: CGFloat = dx >= 0 ? -0.14 : 0.14

        flipContainer.removeAction(forKey: "meleeLunge")
        let strike = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: -nx * 0.3, y: -ny * 0.3, duration: 0.06),
                SKAction.rotate(toAngle: -leanAngle * 0.5, duration: 0.06)
            ]),
            SKAction.group([
                SKAction.move(to: CGPoint(x: nx, y: ny), duration: 0.08),
                SKAction.rotate(toAngle: leanAngle, duration: 0.08)
            ]),
            SKAction.group([
                SKAction.move(to: .zero, duration: 0.12),
                SKAction.rotate(toAngle: 0, duration: 0.12)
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
