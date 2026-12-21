import SpriteKit
import UIKit

/// 第一關《竹林關口》高清手繪底圖節點
/// 中央完整呈現 1125×2000 原圖 `bg_level1_bamboo`，並於左右出血區鏡像自然延展，
/// 搭配 SKSceneScaleMode.aspectFill 確保 iPhone 與 iPad 豎屏均滿屏無黑邊、不裁切城門與造塔位。
final class Level1MapNode: SKNode {

    override init() {
        super.init()
        zPosition = 0
        buildBackground()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildBackground() {
        let mapTexture = ProceduralTextureFactory.shared.mapTexture()
        let artSize = Level1Config.mapArtworkSize // 1125 × 2000
        let bleedWidth = (Level1Config.sceneSize.width - artSize.width) / 2.0 // 187.5

        // 主地圖底圖（原汁原味高清手繪《竹林關口》）
        let mainMap = SKSpriteNode(texture: mapTexture, size: artSize)
        mainMap.position = .zero
        mainMap.zPosition = 1
        addChild(mainMap)

        // 左右出血區：擷取地圖最左 / 最右 18% 條帶並水平鏡像延展，讓 iPad 3:4 寬度無縫滿屏
        if bleedWidth > 0 {
            let stripFraction: CGFloat = 0.18

            let leftStripTex = SKTexture(rect: CGRect(x: 0, y: 0, width: stripFraction, height: 1.0), in: mapTexture)
            let leftBleed = SKSpriteNode(texture: leftStripTex, size: CGSize(width: bleedWidth + 4, height: artSize.height))
            leftBleed.xScale = -1 // 水平鏡像，無接縫對齊左邊界
            leftBleed.position = CGPoint(x: -(artSize.width / 2.0 + bleedWidth / 2.0 - 1), y: 0)
            leftBleed.zPosition = 0
            addChild(leftBleed)

            let rightStripTex = SKTexture(rect: CGRect(x: 1.0 - stripFraction, y: 0, width: stripFraction, height: 1.0), in: mapTexture)
            let rightBleed = SKSpriteNode(texture: rightStripTex, size: CGSize(width: bleedWidth + 4, height: artSize.height))
            rightBleed.xScale = -1 // 水平鏡像，無接縫對齊右邊界
            rightBleed.position = CGPoint(x: artSize.width / 2.0 + bleedWidth / 2.0 - 1, y: 0)
            rightBleed.zPosition = 0
            addChild(rightBleed)
        }
    }
}
