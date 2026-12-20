import SpriteKit
import UIKit

/// 8 個固定圓形石台造塔位節點
final class TowerPadNode: SKNode {
    let spec: TowerPadSpec
    var builtTower: TowerNode?

    private let baseSprite: SKSpriteNode
    private let glowRing: SKShapeNode
    private let selectionRing: SKShapeNode
    private var rangeCircle: SKShapeNode?

    var isEmpty: Bool { builtTower == nil }

    init(spec: TowerPadSpec) {
        self.spec = spec
        self.baseSprite = SKSpriteNode(texture: ProceduralTextureFactory.shared.towerPadTexture())
        self.baseSprite.size = CGSize(width: 128, height: 92)

        self.glowRing = SKShapeNode(ellipseOf: CGSize(width: 118, height: 80))
        self.glowRing.strokeColor = UIColor(red: 1.0, green: 0.92, blue: 0.50, alpha: 0.75)
        self.glowRing.fillColor = .clear
        self.glowRing.lineWidth = 3.5

        self.selectionRing = SKShapeNode(ellipseOf: CGSize(width: 138, height: 98))
        self.selectionRing.strokeColor = UIColor(red: 1.0, green: 0.85, blue: 0.24, alpha: 1.0)
        self.selectionRing.fillColor = UIColor(red: 1.0, green: 0.90, blue: 0.40, alpha: 0.18)
        self.selectionRing.lineWidth = 5
        self.selectionRing.isHidden = true

        super.init()
        self.position = spec.position
        self.zPosition = 25
        self.name = "tower_pad_\(spec.id)"

        addChild(baseSprite)
        addChild(glowRing)
        addChild(selectionRing)

        // 空位微弱呼吸光環提示可造塔
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.25, duration: 1.1),
            SKAction.fadeAlpha(to: 0.85, duration: 1.1)
        ])
        glowRing.run(SKAction.repeatForever(pulse))
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setSelected(_ selected: Bool) {
        selectionRing.isHidden = !selected
        updateRangeCircle(visible: selected)
    }

    func attachTower(_ tower: TowerNode) {
        builtTower?.removeFromParent()
        builtTower = tower
        tower.position = CGPoint(x: 0, y: 24)
        tower.zPosition = 10
        addChild(tower)
        glowRing.isHidden = true
    }

    func removeTower() {
        builtTower?.removeAllSoldiers()
        builtTower?.removeFromParent()
        builtTower = nil
        glowRing.isHidden = false
        updateRangeCircle(visible: false)
    }

    func updateRangeCircle(visible: Bool) {
        rangeCircle?.removeFromParent()
        rangeCircle = nil
        guard visible, let tower = builtTower else { return }

        let circle = SKShapeNode(circleOfRadius: tower.stats.range)
        circle.fillColor = UIColor(red: 0.35, green: 0.80, blue: 1.0, alpha: 0.14)
        circle.strokeColor = UIColor(red: 0.45, green: 0.88, blue: 1.0, alpha: 0.80)
        circle.lineWidth = 3
        circle.zPosition = -2
        addChild(circle)
        rangeCircle = circle
    }
}
