import SpriteKit
import UIKit

/// 戰鬥視覺回饋特效工具（飄字、擊殺金幣、揚塵、刀光弧線、弓箭火花、投石碎石煙塵、寒冰雪花光環、兵營出兵塵霧）
enum BattleEffects {

    /// 受擊飄字（例如 -25、-165）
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
            ? UIColor(red: 1.0, green: 0.44, blue: 0.14, alpha: 1.0)
            : UIColor(red: 1.0, green: 0.25, blue: 0.20, alpha: 1.0)
        label.position = CGPoint(
            x: position.x + CGFloat.random(in: -14...14),
            y: position.y + 42
        )
        label.zPosition = 200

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
        label.position = CGPoint(x: position.x, y: position.y + 28)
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

    /// 腳底輕微揚塵小粒子（行走與奔跑動態質感）
    static func spawnFootDust(in parent: SKNode, at position: CGPoint, movingRight: Bool, scale: CGFloat = 1.0) {
        let count = Int.random(in: 1...2)
        let driftDir: CGFloat = movingRight ? -1 : 1
        for _ in 0..<count {
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 4.5...7.5) * scale)
            puff.fillColor = UIColor(red: 0.90, green: 0.82, blue: 0.66, alpha: 0.58)
            puff.strokeColor = .clear
            puff.position = CGPoint(
                x: position.x + driftDir * CGFloat.random(in: 4...12) + CGFloat.random(in: -4...4),
                y: position.y + CGFloat.random(in: -3...4)
            )
            puff.zPosition = 45
            parent.addChild(puff)

            let drift = SKAction.moveBy(
                x: driftDir * CGFloat.random(in: 8...18),
                y: CGFloat.random(in: 5...12),
                duration: 0.34
            )
            drift.timingMode = .easeOut
            puff.run(SKAction.sequence([
                SKAction.group([
                    drift,
                    SKAction.scale(to: 1.65, duration: 0.34),
                    SKAction.fadeOut(withDuration: 0.34)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 近戰揮砍刀光弧線特效
    static func spawnSlashArc(in parent: SKNode, at position: CGPoint, facingRight: Bool, isFriendly: Bool) {
        let path = CGMutablePath()
        let radius: CGFloat = isFriendly ? 30 : 26
        if facingRight {
            path.addArc(center: .zero, radius: radius, startAngle: .pi * 0.35, endAngle: -.pi * 0.38, clockwise: true)
        } else {
            path.addArc(center: .zero, radius: radius, startAngle: .pi * 0.65, endAngle: .pi * 1.38, clockwise: false)
        }

        let arc = SKShapeNode(path: path)
        arc.position = CGPoint(x: position.x + (facingRight ? 12 : -12), y: position.y + 28)
        arc.strokeColor = isFriendly
            ? UIColor(red: 1.0, green: 0.96, blue: 0.70, alpha: 0.96)
            : UIColor(red: 1.0, green: 0.56, blue: 0.32, alpha: 0.92)
        arc.lineWidth = isFriendly ? 6.5 : 5.5
        arc.lineCap = .round
        arc.glowWidth = 3.0
        arc.zPosition = 168
        arc.setScale(0.65)
        parent.addChild(arc)

        let sweep = SKAction.group([
            SKAction.scale(to: 1.25, duration: 0.16),
            SKAction.rotate(byAngle: facingRight ? -0.35 : 0.35, duration: 0.16),
            SKAction.sequence([
                SKAction.wait(forDuration: 0.05),
                SKAction.fadeOut(withDuration: 0.12)
            ])
        ])
        arc.run(SKAction.sequence([sweep, SKAction.removeFromParent()]))
    }

    /// 近戰砍擊／盾牌格擋火花特效
    static func spawnMeleeSpark(in parent: SKNode, at position: CGPoint, isBlock: Bool = false) {
        let flash = SKShapeNode(circleOfRadius: isBlock ? 15 : 12)
        flash.position = position
        flash.fillColor = isBlock
            ? UIColor(red: 0.72, green: 0.92, blue: 1.0, alpha: 0.88)
            : UIColor(red: 1.0, green: 0.92, blue: 0.42, alpha: 0.92)
        flash.strokeColor = .white
        flash.lineWidth = 2.5
        flash.zPosition = 165
        parent.addChild(flash)

        flash.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.85, duration: 0.16),
                SKAction.fadeOut(withDuration: 0.16)
            ]),
            SKAction.removeFromParent()
        ]))

        let sparkCount = isBlock ? 5 : 7
        for i in 0..<sparkCount {
            let angle = (CGFloat(i) / CGFloat(sparkCount)) * .pi * 2 + CGFloat.random(in: -0.35...0.35)
            let spark = SKShapeNode(rectOf: CGSize(width: 10, height: 3), cornerRadius: 1.5)
            spark.fillColor = isBlock
                ? UIColor(red: 0.85, green: 0.96, blue: 1.0, alpha: 1)
                : UIColor(red: 1.0, green: 0.84, blue: 0.25, alpha: 1)
            spark.strokeColor = .clear
            spark.position = position
            spark.zRotation = angle
            spark.zPosition = 166
            parent.addChild(spark)

            let dist = CGFloat.random(in: 20...38)
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist, duration: 0.19),
                    SKAction.fadeOut(withDuration: 0.19),
                    SKAction.scale(to: 0.3, duration: 0.19)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 箭塔 / 諸葛連弩擊中火花
    static func spawnArrowImpactSpark(in parent: SKNode, at position: CGPoint, isGolden: Bool) {
        let core = SKShapeNode(circleOfRadius: isGolden ? 9 : 7)
        core.position = CGPoint(x: position.x, y: position.y + 24)
        core.fillColor = isGolden
            ? UIColor(red: 1.0, green: 0.90, blue: 0.35, alpha: 0.95)
            : UIColor(red: 1.0, green: 0.96, blue: 0.82, alpha: 0.9)
        core.strokeColor = .clear
        core.zPosition = 164
        parent.addChild(core)

        core.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.7, duration: 0.13),
                SKAction.fadeOut(withDuration: 0.13)
            ]),
            SKAction.removeFromParent()
        ]))

        let rays = isGolden ? 5 : 3
        for idx in 0..<rays {
            let angle = (CGFloat(idx) / CGFloat(rays)) * .pi * 2 + CGFloat.random(in: -0.4...0.4)
            let ray = SKShapeNode(rectOf: CGSize(width: 8, height: 2.5), cornerRadius: 1)
            ray.fillColor = isGolden ? UIColor(red: 1.0, green: 0.82, blue: 0.22, alpha: 1) : .white
            ray.strokeColor = .clear
            ray.position = core.position
            ray.zRotation = angle
            ray.zPosition = 165
            parent.addChild(ray)

            let dist = CGFloat.random(in: 14...24)
            ray.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist, duration: 0.14),
                    SKAction.fadeOut(withDuration: 0.14)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 諸葛連弩齊射金色弩口閃光
    static func spawnMuzzleFlash(in parent: SKNode, at position: CGPoint, isCrossbow: Bool) {
        let ring = SKShapeNode(circleOfRadius: isCrossbow ? 18 : 11)
        ring.position = position
        ring.fillColor = isCrossbow
            ? UIColor(red: 1.0, green: 0.86, blue: 0.28, alpha: 0.65)
            : UIColor(red: 1.0, green: 0.95, blue: 0.78, alpha: 0.45)
        ring.strokeColor = isCrossbow ? UIColor(red: 1.0, green: 0.95, blue: 0.60, alpha: 0.95) : .clear
        ring.lineWidth = 2.5
        ring.zPosition = 152
        parent.addChild(ring)

        ring.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.65, duration: 0.14),
                SKAction.fadeOut(withDuration: 0.14)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    /// 投石塔 / 滾石術爆炸（火光衝擊波 + 煙塵團 + 飛濺碎石塊）
    static func spawnExplosion(in parent: SKNode, at position: CGPoint, radius: CGFloat, isSkill: Bool = false) {
        // 1. 火焰衝擊波
        let ring = SKShapeNode(circleOfRadius: 20)
        ring.position = position
        ring.fillColor = UIColor(red: 1.0, green: isSkill ? 0.44 : 0.60, blue: 0.14, alpha: 0.72)
        ring.strokeColor = UIColor(red: 1.0, green: 0.90, blue: 0.36, alpha: 0.95)
        ring.lineWidth = isSkill ? 6 : 4.5
        ring.zPosition = 160
        parent.addChild(ring)

        let targetScale = max(1.0, radius / 20.0)
        ring.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: targetScale, duration: 0.32),
                SKAction.fadeOut(withDuration: 0.34)
            ]),
            SKAction.removeFromParent()
        ]))

        // 2. 滾滾煙塵粒子
        let smokeCount = isSkill ? 8 : 5
        for _ in 0..<smokeCount {
            let smoke = SKShapeNode(circleOfRadius: CGFloat.random(in: 12...20))
            smoke.fillColor = UIColor(red: 0.38, green: 0.34, blue: 0.30, alpha: 0.55)
            smoke.strokeColor = .clear
            smoke.position = CGPoint(
                x: position.x + CGFloat.random(in: -22...22),
                y: position.y + CGFloat.random(in: -14...14)
            )
            smoke.zPosition = 158
            parent.addChild(smoke)

            let drift = SKAction.moveBy(
                x: CGFloat.random(in: -35...35),
                y: CGFloat.random(in: 24...56),
                duration: 0.52
            )
            drift.timingMode = .easeOut
            smoke.run(SKAction.sequence([
                SKAction.group([
                    drift,
                    SKAction.scale(to: 1.8, duration: 0.52),
                    SKAction.fadeOut(withDuration: 0.52)
                ]),
                SKAction.removeFromParent()
            ]))
        }

        // 3. 四散火花與飛濺碎石
        let sparkCount = isSkill ? 14 : 9
        for idx in 0..<sparkCount {
            let angle = (CGFloat(idx) / CGFloat(sparkCount)) * .pi * 2 + CGFloat.random(in: -0.25...0.25)
            let isRock = idx.isMultiple(of: 3)
            let piece: SKShapeNode
            if isRock {
                piece = SKShapeNode(rectOf: CGSize(width: 9, height: 7), cornerRadius: 2)
                piece.fillColor = UIColor(red: 0.48, green: 0.44, blue: 0.38, alpha: 1)
                piece.strokeColor = UIColor(red: 0.22, green: 0.18, blue: 0.14, alpha: 1)
                piece.lineWidth = 1.4
            } else {
                piece = SKShapeNode(circleOfRadius: isSkill ? 7 : 5)
                piece.fillColor = idx.isMultiple(of: 2)
                    ? UIColor(red: 1.0, green: 0.84, blue: 0.24, alpha: 1)
                    : UIColor(red: 0.96, green: 0.36, blue: 0.12, alpha: 1)
                piece.strokeColor = .clear
            }
            piece.position = position
            piece.zPosition = 162
            parent.addChild(piece)

            let dist = radius * CGFloat.random(in: 0.55...1.0)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist
            piece.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: dx, y: dy, duration: 0.38),
                    SKAction.rotate(byAngle: isRock ? .pi * 2 : 0, duration: 0.38),
                    SKAction.fadeOut(withDuration: 0.38),
                    SKAction.scale(to: 0.25, duration: 0.38)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 寒冰塔開火時從塔身向外擴散的藍色冰霜光環與雪花粒子
    static func spawnTowerFrostPulse(in parent: SKNode, at position: CGPoint, radius: CGFloat) {
        let aura = SKShapeNode(circleOfRadius: 24)
        aura.position = position
        aura.fillColor = UIColor(red: 0.48, green: 0.86, blue: 1.0, alpha: 0.20)
        aura.strokeColor = UIColor(red: 0.72, green: 0.95, blue: 1.0, alpha: 0.95)
        aura.lineWidth = 4
        aura.glowWidth = 3
        aura.zPosition = 153
        parent.addChild(aura)

        let targetScale = max(1.0, (radius * 0.62) / 24.0)
        aura.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: targetScale, duration: 0.38),
                SKAction.fadeOut(withDuration: 0.38)
            ]),
            SKAction.removeFromParent()
        ]))

        spawnSnowflakes(in: parent, at: position, radius: radius * 0.55, count: 7)
    }

    /// 寒冰法球命中冰霜擴散波 + 雪花結晶
    static func spawnFrostNova(in parent: SKNode, at position: CGPoint, radius: CGFloat) {
        let nova = SKShapeNode(circleOfRadius: 18)
        nova.position = position
        nova.fillColor = UIColor(red: 0.52, green: 0.88, blue: 1.0, alpha: 0.40)
        nova.strokeColor = UIColor(red: 0.82, green: 0.97, blue: 1.0, alpha: 0.96)
        nova.lineWidth = 4.5
        nova.glowWidth = 2.5
        nova.zPosition = 155
        parent.addChild(nova)

        let scale = max(1.0, radius / 18.0)
        nova.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: scale, duration: 0.32),
                SKAction.fadeOut(withDuration: 0.35)
            ]),
            SKAction.removeFromParent()
        ]))

        spawnSnowflakes(in: parent, at: position, radius: radius * 0.85, count: 8)
    }

    private static func spawnSnowflakes(in parent: SKNode, at position: CGPoint, radius: CGFloat, count: Int) {
        for idx in 0..<count {
            let angle = (CGFloat(idx) / CGFloat(count)) * .pi * 2 + CGFloat.random(in: -0.3...0.3)
            let flake = SKLabelNode(fontNamed: "AvenirNext-Bold")
            flake.text = "❄"
            flake.fontSize = CGFloat.random(in: 14...20)
            flake.fontColor = UIColor(red: 0.82, green: 0.96, blue: 1.0, alpha: 0.95)
            flake.position = position
            flake.zPosition = 160
            parent.addChild(flake)

            let dist = radius * CGFloat.random(in: 0.45...0.95)
            let move = SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist + 10, duration: 0.45)
            move.timingMode = .easeOut
            flake.run(SKAction.sequence([
                SKAction.group([
                    move,
                    SKAction.rotate(byAngle: .pi * 0.7, duration: 0.45),
                    SKAction.fadeOut(withDuration: 0.45)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 兵營開門出兵揚塵效果
    static func spawnBarracksDeployDust(in parent: SKNode, at position: CGPoint) {
        for idx in 0..<5 {
            let angle = CGFloat(idx) * (.pi * 2 / 5) + CGFloat.random(in: -0.2...0.2)
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 7...11))
            puff.fillColor = UIColor(red: 0.92, green: 0.85, blue: 0.70, alpha: 0.68)
            puff.strokeColor = .clear
            puff.position = CGPoint(x: position.x, y: position.y - 6)
            puff.zPosition = 58
            parent.addChild(puff)

            let dist = CGFloat.random(in: 18...32)
            puff.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: cos(angle) * dist, y: sin(angle) * dist * 0.55 + 6, duration: 0.36),
                    SKAction.scale(to: 1.5, duration: 0.36),
                    SKAction.fadeOut(withDuration: 0.36)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 滾石術：火焰巨石從天而降砸擊目標點，命中時觸發回調
    static func playRollingBoulderSkill(
        in parent: SKNode,
        target: CGPoint,
        radius: CGFloat,
        onImpact: @escaping () -> Void
    ) {
        let marker = SKShapeNode(circleOfRadius: radius)
        marker.position = target
        marker.fillColor = UIColor(red: 1.0, green: 0.35, blue: 0.10, alpha: 0.22)
        marker.strokeColor = UIColor(red: 1.0, green: 0.70, blue: 0.20, alpha: 0.9)
        marker.lineWidth = 4
        marker.zPosition = 150
        parent.addChild(marker)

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
}
