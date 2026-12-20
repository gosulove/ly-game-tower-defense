import SpriteKit
import UIKit

/// 第一關《竹林關口》SpriteKit 地形節點
/// 尺寸 1440×1920（含左右 Bleed Area），確保 iPhone 與 iPad 豎屏使用 aspectFill 時滿屏無黑邊
final class Level1MapNode: SKNode {

    override init() {
        super.init()
        zPosition = 0
        buildTerrainLayers()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildTerrainLayers() {
        // 1. 基礎草地與遠山天空（覆蓋完整 1440×1920 含出血區）
        let ground = SKSpriteNode(
            color: UIColor(red: 0.66, green: 0.78, blue: 0.45, alpha: 1.0),
            size: Level1Config.sceneSize
        )
        ground.zPosition = 0
        addChild(ground)

        // 2. 上方水墨遠山與淡青天空
        let sky = SKSpriteNode(
            color: UIColor(red: 0.84, green: 0.92, blue: 0.86, alpha: 1.0),
            size: CGSize(width: 1440, height: 520)
        )
        sky.position = CGPoint(x: 0, y: 740)
        sky.zPosition = 1
        addChild(sky)

        addMountain(at: CGPoint(x: -440, y: 690), width: 640, height: 340, color: UIColor(red: 0.60, green: 0.75, blue: 0.60, alpha: 1))
        addMountain(at: CGPoint(x: 240, y: 660), width: 680, height: 360, color: UIColor(red: 0.56, green: 0.73, blue: 0.55, alpha: 1))
        addMountain(at: CGPoint(x: 560, y: 640), width: 520, height: 300, color: UIColor(red: 0.62, green: 0.77, blue: 0.58, alpha: 1))

        // 3. 柔軟草丘層次
        addHillPatch(rect: CGRect(x: -720, y: 120, width: 1440, height: 480), color: UIColor(red: 0.71, green: 0.82, blue: 0.48, alpha: 0.85))
        addHillPatch(rect: CGRect(x: -720, y: -580, width: 1440, height: 540), color: UIColor(red: 0.64, green: 0.77, blue: 0.43, alpha: 0.85))

        // 4. 貫穿左右出血區的清澈溪流
        addStream()

        // 5. S 形黃土山道（先外描邊、再土黃主體、再碎石紋理）
        addMountainRoad()

        // 6. 跨溪木橋
        addWoodenBridge()

        // 7. 左上角竹林關口城牆與關門（敵軍出兵處）
        addNorthBambooGate()

        // 8. 底部中央偏右主城牆與城門（我方防守終點）
        addSouthCityGate()

        // 9. 竹林、桃花樹、青松、木欄與哨塔（含左右出血區延展，iPad 視覺更豐滿）
        addEnvironmentDecorations()
    }

    private func addMountain(at center: CGPoint, width: CGFloat, height: CGFloat, color: UIColor) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: center.x - width / 2, y: center.y - height / 2))
        path.addQuadCurve(
            to: CGPoint(x: center.x + width / 2, y: center.y - height / 2),
            control: CGPoint(x: center.x, y: center.y + height * 0.75)
        )
        path.closeSubpath()

        let node = SKShapeNode(path: path)
        node.fillColor = color
        node.strokeColor = UIColor(red: 0.42, green: 0.58, blue: 0.46, alpha: 0.45)
        node.lineWidth = 3
        node.zPosition = 2
        addChild(node)
    }

    private func addHillPatch(rect: CGRect, color: UIColor) {
        let node = SKShapeNode(ellipseIn: rect)
        node.fillColor = color
        node.strokeColor = .clear
        node.zPosition = 3
        addChild(node)
    }

    private func addStream() {
        let streamPath = CGMutablePath()
        streamPath.move(to: CGPoint(x: -740, y: 185))
        streamPath.addCurve(
            to: CGPoint(x: 15, y: 0),
            control1: CGPoint(x: -440, y: 115),
            control2: CGPoint(x: -180, y: 110)
        )
        streamPath.addCurve(
            to: CGPoint(x: 740, y: -210),
            control1: CGPoint(x: 240, y: -115),
            control2: CGPoint(x: 490, y: -135)
        )

        // 河岸泥邊
        let bank = SKShapeNode(path: streamPath)
        bank.strokeColor = UIColor(red: 0.44, green: 0.56, blue: 0.36, alpha: 1)
        bank.lineWidth = 104
        bank.lineCap = .round
        bank.zPosition = 4
        addChild(bank)

        // 藍綠溪水
        let water = SKShapeNode(path: streamPath)
        water.strokeColor = UIColor(red: 0.54, green: 0.79, blue: 0.84, alpha: 1)
        water.lineWidth = 84
        water.lineCap = .round
        water.zPosition = 5
        addChild(water)

        // 溪面波紋高光
        let ripple = SKShapeNode(path: streamPath)
        ripple.strokeColor = UIColor(red: 0.80, green: 0.94, blue: 0.96, alpha: 0.55)
        ripple.lineWidth = 14
        ripple.lineCap = .round
        ripple.zPosition = 6
        addChild(ripple)
    }

    private func addMountainRoad() {
        let points = Level1Config.roadWaypoints
        guard points.count >= 2 else { return }

        let path = CGMutablePath()
        path.move(to: points[0])
        for idx in 1..<(points.count - 1) {
            let current = points[idx]
            let next = points[idx + 1]
            let mid = CGPoint(x: (current.x + next.x) / 2, y: (current.y + next.y) / 2)
            path.addQuadCurve(to: mid, control: current)
        }
        if let last = points.last {
            path.addLine(to: last)
        }

        // 外側土坡描邊
        let outline = SKShapeNode(path: path)
        outline.strokeColor = UIColor(red: 0.56, green: 0.46, blue: 0.32, alpha: 0.9)
        outline.lineWidth = 102
        outline.lineCap = .round
        outline.lineJoin = .round
        outline.zPosition = 7
        addChild(outline)

        // 主體黃土路徑
        let road = SKShapeNode(path: path)
        road.strokeColor = UIColor(red: 0.90, green: 0.81, blue: 0.62, alpha: 1.0)
        road.lineWidth = 88
        road.lineCap = .round
        road.lineJoin = .round
        road.zPosition = 8
        addChild(road)

        // 路心淺色高光
        let centerGlow = SKShapeNode(path: path)
        centerGlow.strokeColor = UIColor(red: 0.95, green: 0.88, blue: 0.72, alpha: 0.65)
        centerGlow.lineWidth = 34
        centerGlow.lineCap = .round
        centerGlow.lineJoin = .round
        centerGlow.zPosition = 9
        addChild(centerGlow)
    }

    private func addWoodenBridge() {
        let bridge = SKNode()
        bridge.position = Level1Config.bridgeCenter
        bridge.zRotation = Level1Config.bridgeAngle
        bridge.zPosition = 12

        // 橋面木板
        let deck = SKShapeNode(rectOf: CGSize(width: 175, height: 96), cornerRadius: 12)
        deck.fillColor = UIColor(red: 0.68, green: 0.44, blue: 0.24, alpha: 1)
        deck.strokeColor = UIColor(red: 0.28, green: 0.18, blue: 0.10, alpha: 1)
        deck.lineWidth = 4
        bridge.addChild(deck)

        // 橫向木板縫線
        for offset in stride(from: -70.0, through: 70.0, by: 20.0) {
            let plank = SKShapeNode(rectOf: CGSize(width: 3, height: 88))
            plank.fillColor = UIColor(red: 0.45, green: 0.27, blue: 0.14, alpha: 0.85)
            plank.strokeColor = .clear
            plank.position = CGPoint(x: offset, y: 0)
            bridge.addChild(plank)
        }

        // 左右木欄杆
        for railY in [-46.0, 46.0] {
            let rail = SKShapeNode(rectOf: CGSize(width: 184, height: 12), cornerRadius: 4)
            rail.fillColor = UIColor(red: 0.56, green: 0.34, blue: 0.16, alpha: 1)
            rail.strokeColor = UIColor(red: 0.26, green: 0.16, blue: 0.10, alpha: 1)
            rail.lineWidth = 3
            rail.position = CGPoint(x: 0, y: railY)
            bridge.addChild(rail)
        }

        addChild(bridge)
    }

    private func addNorthBambooGate() {
        let gateNode = SKNode()
        gateNode.position = CGPoint(x: -245, y: 545)
        gateNode.zPosition = 20

        // 延伸白牆灰瓦（左右貫穿關口）
        let wall = SKShapeNode(rectOf: CGSize(width: 560, height: 48), cornerRadius: 4)
        wall.fillColor = UIColor(red: 0.90, green: 0.88, blue: 0.81, alpha: 1)
        wall.strokeColor = UIColor(red: 0.30, green: 0.24, blue: 0.20, alpha: 1)
        wall.lineWidth = 3.5
        wall.zRotation = 0.24
        wall.position = CGPoint(x: -30, y: 12)
        gateNode.addChild(wall)

        // 紅漆關門門框
        let frame = SKShapeNode(rectOf: CGSize(width: 126, height: 92), cornerRadius: 8)
        frame.fillColor = UIColor(red: 0.72, green: 0.24, blue: 0.18, alpha: 1)
        frame.strokeColor = UIColor(red: 0.26, green: 0.15, blue: 0.10, alpha: 1)
        frame.lineWidth = 3.5
        gateNode.addChild(frame)

        let opening = SKShapeNode(rectOf: CGSize(width: 88, height: 74), cornerRadius: 6)
        opening.fillColor = UIColor(red: 0.44, green: 0.28, blue: 0.18, alpha: 1)
        opening.strokeColor = .clear
        opening.position = CGPoint(x: 0, y: -9)
        gateNode.addChild(opening)

        // 青灰雙翹飛簷屋頂
        let roofPath = CGMutablePath()
        roofPath.move(to: CGPoint(x: -92, y: 38))
        roofPath.addQuadCurve(to: CGPoint(x: 0, y: 88), control: CGPoint(x: -44, y: 46))
        roofPath.addQuadCurve(to: CGPoint(x: 92, y: 38), control: CGPoint(x: 44, y: 46))
        roofPath.closeSubpath()

        let roof = SKShapeNode(path: roofPath)
        roof.fillColor = UIColor(red: 0.35, green: 0.41, blue: 0.46, alpha: 1)
        roof.strokeColor = UIColor(red: 0.20, green: 0.22, blue: 0.26, alpha: 1)
        roof.lineWidth = 3.5
        gateNode.addChild(roof)

        addChild(gateNode)
    }

    private func addSouthCityGate() {
        let gateGroup = SKNode()
        gateGroup.position = CGPoint(x: 145, y: -730)
        gateGroup.zPosition = 22

        // 延展石砌城牆（左右跨出血區）
        let longWall = SKShapeNode(rectOf: CGSize(width: 1600, height: 140), cornerRadius: 6)
        longWall.fillColor = UIColor(red: 0.77, green: 0.73, blue: 0.65, alpha: 1)
        longWall.strokeColor = UIColor(red: 0.30, green: 0.25, blue: 0.20, alpha: 1)
        longWall.lineWidth = 4
        longWall.zRotation = 0.28
        longWall.position = CGPoint(x: 0, y: -45)
        gateGroup.addChild(longWall)

        // 中央城門樓基座
        let bastion = SKShapeNode(rectOf: CGSize(width: 220, height: 150), cornerRadius: 10)
        bastion.fillColor = UIColor(red: 0.80, green: 0.75, blue: 0.66, alpha: 1)
        bastion.strokeColor = UIColor(red: 0.28, green: 0.22, blue: 0.16, alpha: 1)
        bastion.lineWidth = 4
        gateGroup.addChild(bastion)

        // 拱形城門洞
        let arch = SKShapeNode(rectOf: CGSize(width: 82, height: 84), cornerRadius: 28)
        arch.fillColor = UIColor(red: 0.32, green: 0.22, blue: 0.16, alpha: 1)
        arch.strokeColor = UIColor(red: 0.24, green: 0.16, blue: 0.12, alpha: 1)
        arch.lineWidth = 3.5
        arch.position = CGPoint(x: 0, y: -34)
        gateGroup.addChild(arch)

        // 城樓閣樓與青瓦飛簷
        let pavilion = SKShapeNode(rectOf: CGSize(width: 144, height: 58), cornerRadius: 6)
        pavilion.fillColor = UIColor(red: 0.68, green: 0.25, blue: 0.18, alpha: 1)
        pavilion.strokeColor = UIColor(red: 0.26, green: 0.14, blue: 0.10, alpha: 1)
        pavilion.lineWidth = 3.5
        pavilion.position = CGPoint(x: 0, y: 92)
        gateGroup.addChild(pavilion)

        let roofPath = CGMutablePath()
        roofPath.move(to: CGPoint(x: -112, y: 112))
        roofPath.addQuadCurve(to: CGPoint(x: 0, y: 170), control: CGPoint(x: -55, y: 124))
        roofPath.addQuadCurve(to: CGPoint(x: 112, y: 112), control: CGPoint(x: 55, y: 124))
        roofPath.closeSubpath()
        let roof = SKShapeNode(path: roofPath)
        roof.fillColor = UIColor(red: 0.30, green: 0.37, blue: 0.44, alpha: 1)
        roof.strokeColor = UIColor(red: 0.18, green: 0.20, blue: 0.24, alpha: 1)
        roof.lineWidth = 3.5
        gateGroup.addChild(roof)

        // 城門兩側紅燈籠
        for lx in [-68.0, 68.0] {
            let lantern = SKShapeNode(ellipseOf: CGSize(width: 22, height: 28))
            lantern.fillColor = UIColor(red: 0.92, green: 0.24, blue: 0.16, alpha: 1)
            lantern.strokeColor = UIColor(red: 0.98, green: 0.80, blue: 0.28, alpha: 1)
            lantern.lineWidth = 2.5
            lantern.position = CGPoint(x: lx, y: -8)
            gateGroup.addChild(lantern)
        }

        addChild(gateGroup)
    }

    private func addEnvironmentDecorations() {
        // 竹林群（含左右出血區）
        let bambooSpots: [CGPoint] = [
            CGPoint(x: -440, y: 580), CGPoint(x: -380, y: 610), CGPoint(x: -540, y: 490),
            CGPoint(x: -115, y: 635), CGPoint(x: 420, y: 540), CGPoint(x: 520, y: 470),
            CGPoint(x: -560, y: 120), CGPoint(x: 560, y: 120), CGPoint(x: -560, y: -420),
            CGPoint(x: 540, y: -420)
        ]
        for spot in bambooSpots {
            addBambooCluster(at: spot)
        }

        // 粉紅桃花樹
        let blossomSpots: [CGPoint] = [
            CGPoint(x: 365, y: 445),
            CGPoint(x: 410, y: 205),
            CGPoint(x: 415, y: -450),
            CGPoint(x: -365, y: -690),
            CGPoint(x: -520, y: -640)
        ]
        for spot in blossomSpots {
            addBlossomTree(at: spot)
        }

        // 青松
        let pineSpots: [CGPoint] = [
            CGPoint(x: -405, y: -25),
            CGPoint(x: 380, y: -260),
            CGPoint(x: -520, y: -220),
            CGPoint(x: 520, y: -150)
        ]
        for spot in pineSpots {
            addPineTree(at: spot)
        }

        // 點綴圓石與木欄
        let rockSpots: [CGPoint] = [
            CGPoint(x: -330, y: 185), CGPoint(x: 190, y: 430),
            CGPoint(x: 245, y: -255), CGPoint(x: -320, y: -560)
        ]
        for spot in rockSpots {
            let rock = SKShapeNode(ellipseOf: CGSize(width: 44, height: 28))
            rock.fillColor = UIColor(red: 0.56, green: 0.58, blue: 0.56, alpha: 1)
            rock.strokeColor = UIColor(red: 0.30, green: 0.30, blue: 0.28, alpha: 1)
            rock.lineWidth = 2.5
            rock.position = spot
            rock.zPosition = 11
            addChild(rock)
        }
    }

    private func addBambooCluster(at point: CGPoint) {
        let cluster = SKNode()
        cluster.position = point
        cluster.zPosition = 14

        for idx in -1...1 {
            let stalk = SKShapeNode(rectOf: CGSize(width: 12, height: 155 + CGFloat(abs(idx) * 20)), cornerRadius: 5)
            stalk.fillColor = UIColor(red: 0.42, green: 0.65, blue: 0.32, alpha: 1)
            stalk.strokeColor = UIColor(red: 0.22, green: 0.38, blue: 0.18, alpha: 1)
            stalk.lineWidth = 2.2
            stalk.position = CGPoint(x: CGFloat(idx) * 18, y: 0)
            stalk.zRotation = CGFloat(idx) * 0.05
            cluster.addChild(stalk)

            let leaves = SKShapeNode(ellipseOf: CGSize(width: 56, height: 26))
            leaves.fillColor = UIColor(red: 0.34, green: 0.58, blue: 0.28, alpha: 0.92)
            leaves.strokeColor = .clear
            leaves.position = CGPoint(x: CGFloat(idx) * 20, y: 74)
            cluster.addChild(leaves)
        }
        addChild(cluster)
    }

    private func addBlossomTree(at point: CGPoint) {
        let tree = SKNode()
        tree.position = point
        tree.zPosition = 15

        let trunk = SKShapeNode(rectOf: CGSize(width: 18, height: 64), cornerRadius: 6)
        trunk.fillColor = UIColor(red: 0.48, green: 0.32, blue: 0.22, alpha: 1)
        trunk.strokeColor = UIColor(red: 0.28, green: 0.18, blue: 0.12, alpha: 1)
        trunk.lineWidth = 2.5
        trunk.position = CGPoint(x: 0, y: -22)
        tree.addChild(trunk)

        let puffs: [(CGPoint, CGFloat)] = [
            (CGPoint(x: 0, y: 24), 46),
            (CGPoint(x: -34, y: 6), 34),
            (CGPoint(x: 34, y: 8), 34)
        ]
        for (offset, radius) in puffs {
            let blossom = SKShapeNode(circleOfRadius: radius)
            blossom.fillColor = UIColor(red: 0.98, green: 0.68, blue: 0.72, alpha: 0.96)
            blossom.strokeColor = UIColor(red: 0.78, green: 0.42, blue: 0.48, alpha: 0.85)
            blossom.lineWidth = 2.5
            blossom.position = offset
            tree.addChild(blossom)
        }
        addChild(tree)
    }

    private func addPineTree(at point: CGPoint) {
        let tree = SKNode()
        tree.position = point
        tree.zPosition = 15

        let trunk = SKShapeNode(rectOf: CGSize(width: 20, height: 70), cornerRadius: 6)
        trunk.fillColor = UIColor(red: 0.46, green: 0.30, blue: 0.18, alpha: 1)
        trunk.strokeColor = UIColor(red: 0.26, green: 0.16, blue: 0.10, alpha: 1)
        trunk.lineWidth = 2.5
        trunk.position = CGPoint(x: 0, y: -22)
        tree.addChild(trunk)

        for (offset, size) in [(CGPoint(x: 0, y: 30), CGSize(width: 108, height: 48)),
                               (CGPoint(x: -34, y: 8), CGSize(width: 78, height: 38)),
                               (CGPoint(x: 36, y: 12), CGSize(width: 74, height: 36))] {
            let canopy = SKShapeNode(ellipseOf: size)
            canopy.fillColor = UIColor(red: 0.30, green: 0.56, blue: 0.28, alpha: 1)
            canopy.strokeColor = UIColor(red: 0.18, green: 0.36, blue: 0.16, alpha: 1)
            canopy.lineWidth = 2.5
            canopy.position = offset
            tree.addChild(canopy)
        }
        addChild(tree)
    }
}
