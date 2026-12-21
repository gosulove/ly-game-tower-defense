import SpriteKit
import UIKit

/// 敵軍單位節點（採用高清手繪透明 PNG、頭頂血條、冰霜減速與近戰攔截）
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

    // 視覺子節點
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

        addChild(frostOverlay)
        addChild(spriteNode)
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

        // Q 版行進輕微彈跳感
        let bounce = SKAction.sequence([
            SKAction.moveBy(x: 0, y: type.stats.isBoss ? 3 : 5, duration: 0.20),
            SKAction.moveBy(x: 0, y: type.stats.isBoss ? -3 : -5, duration: 0.20)
        ])
        spriteNode.run(SKAction.repeatForever(bounce))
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

        if let blocker = blockingSoldier, !blocker.isDead, blocker.parent != nil {
            meleeCooldown -= dt
            if meleeCooldown <= 0 {
                meleeCooldown = stats.meleeInterval
                blocker.takeDamage(stats.meleeDamage)
                playMeleeNudge(toward: blocker.position)
            }
            return
        } else {
            blockingSoldier = nil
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
            let movingRight = dx > 0
            let shouldFlip = (movingRight != enemyType.defaultFacesRight)
            spriteNode.xScale = shouldFlip ? -1 : 1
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

        spriteNode.removeAction(forKey: "hitFlash")
        let flash = SKAction.sequence([
            SKAction.colorize(with: .white, colorBlendFactor: 0.65, duration: 0.05),
            SKAction.colorize(
                with: slowRemaining > 0 ? UIColor(red: 0.45, green: 0.85, blue: 1.0, alpha: 1) : .white,
                colorBlendFactor: slowRemaining > 0 ? 0.35 : 0.0,
                duration: 0.09
            )
        ])
        spriteNode.run(flash, withKey: "hitFlash")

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

    private func playMeleeNudge(toward point: CGPoint) {
        let dx = point.x - position.x
        let dy = point.y - position.y
        let len = max(1, hypot(dx, dy))
        let nudge = SKAction.sequence([
            SKAction.moveBy(x: (dx / len) * 8, y: (dy / len) * 8, duration: 0.08),
            SKAction.moveBy(x: -(dx / len) * 8, y: -(dy / len) * 8, duration: 0.10)
        ])
        spriteNode.run(nudge)
    }

    private func playDeathAnimation() {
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
