import SpriteKit
import UIKit

/// 戰鬥視覺回饋特效工具（飄字、擊殺金幣、爆炸、冰霜波、滾石術砸擊、援軍召喚陣）
enum BattleEffects {

    /// 受擊飄字（例如 -25、-120）
    static func spawnDamageText(
        in parent: SKNode,
        at position: CGPoint,
        amount: Int,
        isHeavy: Bool = false
    ) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = "-\(amount)"
        label.fontSize = isHeavy ? 34 : 25
        label.fontColor = isHeavy
            ? UIColor(red: 1.0, green: 0.42, blue: 0.14, alpha: 1.0)
            : UIColor(red: 1.0, green: 0.25, blue: 0.20, alpha: 1.0)
        label.position = CGPoint(
            x: position.x + CGFloat.random(in: -14...14),
            y: position.y + 38
        )
        label.zPosition = 200

        // 深色描邊陰影提升可讀性
        let shadow = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        shadow.text = label.text
        shadow.fontSize = label.fontSize
        shadow.fontColor = UIColor(red: 0.20, green: 0.10, blue: 0.06, alpha: 0.92)
        shadow.position = CGPoint(x: 2, y: -2)
        shadow.zPosition = -1
        label.addChild(shadow)

        parent.addChild(label)

        let rise = SKAction.moveBy(x: 0, y: isHeavy ? 58 : 42, duration: 0.65)
        rise.timingMode = .easeOut
        let pop = SKAction.sequence([
            SKAction.scale(to: isHeavy ? 1.25 : 1.12, duration: 0.10),
            SKAction.scale(to: 1.0, duration: 0.15)
        ])
        let fade = SKAction.sequence([
            SKAction.wait(forDuration: 0.35),
            SKAction.fadeOut(withDuration: 0.30)
        ])
        label.run(SKAction.sequence([
            SKAction.group([rise, pop, fade]),
            SKAction.removeFromParent()
        ]))
    }

    /// 擊殺金幣飄字（例如 +15）
    static func spawnGoldPopup(in parent: SKNode, at position: CGPoint, amount: Int) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = "+\(amount)"
        label.fontSize = 27
        label.fontColor = UIColor(red: 1.0, green: 0.86, blue: 0.24, alpha: 1.0)
        label.position = CGPoint(x: position.x, y: position.y + 24)
        label.zPosition = 205

        let shadow = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        shadow.text = label.text
        shadow.fontSize = label.fontSize
        shadow.fontColor = UIColor(red: 0.28, green: 0.16, blue: 0.04, alpha: 0.95)
        shadow.position = CGPoint(x: 2, y: -2)
        shadow.zPosition = -1
        label.addChild(shadow)

        parent.addChild(label)

        let moveUp = SKAction.moveBy(x: 0, y: 54, duration: 0.85)
        moveUp.timingMode = .easeOut
        let fade = SKAction.sequence([
            SKAction.wait(forDuration: 0.45),
            SKAction.fadeOut(withDuration: 0.40)
        ])
        label.run(SKAction.sequence([
            SKAction.group([moveUp, fade]),
            SKAction.removeFromParent()
        ]))
    }

    /// 投石塔 / 滾石術爆炸衝擊波
    static func spawnExplosion(in parent: SKNode, at position: CGPoint, radius: CGFloat, isSkill: Bool = false) {
        let ring = SKShapeNode(circleOfRadius: 18)
        ring.position = position
        ring.fillColor = UIColor(red: 1.0, green: isSkill ? 0.45 : 0.62, blue: 0.14, alpha: 0.68)
        ring.strokeColor = UIColor(red: 1.0, green: 0.88, blue: 0.34, alpha: 0.95)
        ring.lineWidth = isSkill ? 6 : 4
        ring.zPosition = 160
        parent.addChild(ring)

        let targetScale = max(1.0, radius / 18.0)
        ring.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: targetScale, duration: 0.32),
                SKAction.fadeOut(withDuration: 0.34)
            ]),
            SKAction.removeFromParent()
        ]))

        // 四散火花粒子
        let sparkCount = isSkill ? 14 : 8
        for idx in 0..<sparkCount {
            let angle = (CGFloat(idx) / CGFloat(sparkCount)) * .pi * 2 + CGFloat.random(in: -0.2...0.2)
            let spark = SKShapeNode(circleOfRadius: isSkill ? 7 : 5)
            spark.fillColor = idx.isMultiple(of: 2)
                ? UIColor(red: 1.0, green: 0.82, blue: 0.22, alpha: 1)
                : UIColor(red: 0.96, green: 0.36, blue: 0.12, alpha: 1)
            spark.strokeColor = .clear
            spark.position = position
            spark.zPosition = 162
            parent.addChild(spark)

            let dist = radius * CGFloat.random(in: 0.55...0.95)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: dx, y: dy, duration: 0.35),
                    SKAction.fadeOut(withDuration: 0.35),
                    SKAction.scale(to: 0.2, duration: 0.35)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 寒冰塔冰霜擴散波
    static func spawnFrostNova(in parent: SKNode, at position: CGPoint, radius: CGFloat) {
        let nova = SKShapeNode(circleOfRadius: 16)
        nova.position = position
        nova.fillColor = UIColor(red: 0.52, green: 0.88, blue: 1.0, alpha: 0.38)
        nova.strokeColor = UIColor(red: 0.78, green: 0.96, blue: 1.0, alpha: 0.95)
        nova.lineWidth = 4
        nova.zPosition = 155
        parent.addChild(nova)

        let scale = max(1.0, radius / 16.0)
        nova.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: scale, duration: 0.30),
                SKAction.fadeOut(withDuration: 0.34)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    /// 滾石術：火焰巨石從天而降砸擊目標點，命中時觸發回調
    static func playRollingBoulderSkill(
        in parent: SKNode,
        target: CGPoint,
        radius: CGFloat,
        onImpact: @escaping () -> Void
    ) {
        // 目標警示圈
        let marker = SKShapeNode(circleOfRadius: radius)
        marker.position = target
        marker.fillColor = UIColor(red: 1.0, green: 0.35, blue: 0.10, alpha: 0.22)
        marker.strokeColor = UIColor(red: 1.0, green: 0.70, blue: 0.20, alpha: 0.9)
        marker.lineWidth = 4
        marker.zPosition = 150
        parent.addChild(marker)

        // 火焰巨石從高空斜落滾下
        let boulder = SKSpriteNode(texture: ProceduralTextureFactory.shared.boulderTexture(isFlaming: true))
        boulder.size = CGSize(width: 96, height: 96)
        boulder.position = CGPoint(x: target.x - 160, y: target.y + 340)
        boulder.zPosition = 180
        parent.addChild(boulder)

        let drop = SKAction.move(to: target, duration: 0.38)
        drop.timingMode = .easeIn
        let spin = SKAction.rotate(byAngle: -.pi * 3.5, duration: 0.38)

        boulder.run(SKAction.sequence([
            SKAction.group([drop, spin]),
            SKAction.run {
                marker.removeFromParent()
                spawnExplosion(in: parent, at: target, radius: radius, isSkill: true)
                onImpact()
            },
            SKAction.group([
                SKAction.scale(to: 1.35, duration: 0.14),
                SKAction.fadeOut(withDuration: 0.14)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    /// 召喚援軍光陣特效
    static func spawnSummonCircle(in parent: SKNode, at position: CGPoint) {
        let circle = SKShapeNode(circleOfRadius: 56)
        circle.position = position
        circle.fillColor = UIColor(red: 1.0, green: 0.84, blue: 0.30, alpha: 0.28)
        circle.strokeColor = UIColor(red: 1.0, green: 0.90, blue: 0.45, alpha: 0.95)
        circle.lineWidth = 4
        circle.zPosition = 148
        parent.addChild(circle)

        circle.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.35, duration: 0.45),
                SKAction.fadeOut(withDuration: 0.45)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    /// 近戰砍擊／盾牌格擋火花特效
    static func spawnMeleeSpark(in parent: SKNode, at position: CGPoint, isBlock: Bool = false) {
        let flash = SKShapeNode(circleOfRadius: isBlock ? 14 : 11)
        flash.position = position
        flash.fillColor = isBlock
            ? UIColor(red: 0.72, green: 0.92, blue: 1.0, alpha: 0.85)
            : UIColor(red: 1.0, green: 0.92, blue: 0.42, alpha: 0.90)
        flash.strokeColor = .white
        flash.lineWidth = 2.5
        flash.zPosition = 165
        parent.addChild(flash)

        flash.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.75, duration: 0.16),
                SKAction.fadeOut(withDuration: 0.16)
            ]),
            SKAction.removeFromParent()
        ]))

        let sparkCount = isBlock ? 4 : 6
        for i in 0..<sparkCount {
            let angle = (CGFloat(i) / CGFloat(sparkCount)) * .pi * 2 + CGFloat.random(in: -0.35...0.35)
            let spark = SKShapeNode(rectOf: CGSize(width: 9, height: 3), cornerRadius: 1.5)
            spark.fillColor = isBlock
                ? UIColor(red: 0.85, green: 0.96, blue: 1.0, alpha: 1)
                : UIColor(red: 1.0, green: 0.84, blue: 0.25, alpha: 1)
            spark.strokeColor = .clear
            spark.position = position
            spark.zRotation = angle
            spark.zPosition = 166
            parent.addChild(spark)

            let dist = CGFloat.random(in: 18...34)
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist, duration: 0.18),
                    SKAction.fadeOut(withDuration: 0.18),
                    SKAction.scale(to: 0.3, duration: 0.18)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }
}
