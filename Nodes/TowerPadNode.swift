import SpriteKit
import UIKit

/// 8 個固定圓形造塔位互動節點（精準疊加於 bg_level1_bamboo 手繪圓形石台中心）
final class TowerPadNode: SKNode {
    let spec: TowerPadSpec
    var builtTower: TowerNode?

    private let glowRing: SKShapeNode
    private let selectionRing: SKShapeNode
    private var rangeCircle: SKShapeNode?

    var isEmpty: Bool { builtTower == nil }

    init(spec: TowerPadSpec) {
        self.spec = spec

        // 保留底圖手繪圓形石台原貌，僅在空位疊加柔和金色呼吸光環提示可點選造塔
        self.glowRing = SKShapeNode(ellipseOf: CGSize(width: 152, height: 96))
        self.glowRing.strokeColor = UIColor(red: 1.0, green: 0.93, blue: 0.52, alpha: 0.88)
        self.glowRing.fillColor = UIColor(red: 1.0, green: 0.96, blue: 0.72, alpha: 0.14)
        self.glowRing.lineWidth = 4

        self.selectionRing = SKShapeNode(ellipseOf: CGSize(width: 164, height: 106))
        self.selectionRing.strokeColor = UIColor(red: 1.0, green: 0.86, blue: 0.24, alpha: 1.0)
        self.selectionRing.fillColor = UIColor(red: 1.0, green: 0.92, blue: 0.42, alpha: 0.22)
        self.selectionRing.lineWidth = 5
        self.selectionRing.isHidden = true

        super.init()
        self.position = spec.position
        // 根據 Y 座標自動調整深度，確保下方防禦塔與單位自然疊在上方前面
        self.zPosition = 28 + (1000 - spec.position.y) * 0.02
        self.name = "tower_pad_\(spec.id)"

        addChild(glowRing)
        addChild(selectionRing)

        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.28, duration: 1.05),
            SKAction.fadeAlpha(to: 0.92, duration: 1.05)
        ])
        glowRing.run(SKAction.repeatForever(pulse))
    }

    /// 放大點擊判定熱區（支援點擊空圓盤或已建防禦塔主體，並友善 iPhone 邊緣塔位）
    func tapDistance(to worldPoint: CGPoint) -> CGFloat? {
        let dx = worldPoint.x - position.x
        let dy = worldPoint.y - position.y
        // 若已建塔，連同塔身上半部一併納入點擊範圍
        let centerYOffset: CGFloat = isEmpty ? 0 : 28
        let adjustedDy = (worldPoint.y - (position.y + centerYOffset))
        let rx: CGFloat = 104
        let ry: CGFloat = isEmpty ? 84 : 108
        let normalized = (dx * dx) / (rx * rx) + (adjustedDy * adjustedDy) / (ry * ry)
        guard normalized <= 1.0 else { return nil }
        return hypot(dx, dy)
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
        tower.position = CGPoint(x: 0, y: -12)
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
        circle.strokeColor = UIColor(red: 0.48, green: 0.90, blue: 1.0, alpha: 0.85)
        circle.lineWidth = 3.5
        circle.zPosition = -2
        addChild(circle)
        rangeCircle = circle
    }
}
