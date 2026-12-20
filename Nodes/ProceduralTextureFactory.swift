import SpriteKit
import UIKit

/// 古風 Q 版程式化紋理工廠（以 CoreGraphics 繪製清晰向量貼圖並快取，未來可無縫替換為美術切圖）
final class ProceduralTextureFactory {
    static let shared = ProceduralTextureFactory()

    private var cache: [String: SKTexture] = [:]

    private init() {}

    // MARK: - Tower Textures

    func towerTexture(type: TowerType, level: Int) -> SKTexture {
        let key = "tower_\(type.rawValue)_lv\(level)"
        if let cached = cache[key] { return cached }

        let size = CGSize(width: 140, height: 156)
        let image = render(size: size) { ctx in
            // 底部柔和陰影
            ctx.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor)
            ctx.fillEllipse(in: CGRect(x: 20, y: 118, width: 100, height: 26))

            switch type {
            case .arrow:
                drawArrowTower(in: ctx, level: level)
            case .catapult:
                drawCatapultTower(in: ctx, level: level)
            case .frost:
                drawFrostTower(in: ctx, level: level)
            case .barracks:
                drawBarracksTower(in: ctx, level: level)
            }
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    // MARK: - Enemy Textures

    func enemyTexture(type: EnemyType) -> SKTexture {
        let key = "enemy_\(type.rawValue)"
        if let cached = cache[key] { return cached }

        let size = type.stats.isBoss ? CGSize(width: 144, height: 126) : CGSize(width: 92, height: 96)
        let image = render(size: size) { ctx in
            switch type {
            case .shortLegInfantry:
                drawShortLegInfantry(in: ctx)
            case .maskedBandit:
                drawMaskedBandit(in: ctx)
            case .heavyShieldFatty:
                drawHeavyShieldFatty(in: ctx)
            case .woodenHorseCavalry:
                drawWoodenHorseCavalry(in: ctx)
            case .siegeRamBoss:
                drawSiegeRamBoss(in: ctx)
            }
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    // MARK: - Friendly Soldier Texture

    func soldierTexture(isReinforcement: Bool) -> SKTexture {
        let key = isReinforcement ? "soldier_reinforcement" : "soldier_barracks"
        if let cached = cache[key] { return cached }

        let image = render(size: CGSize(width: 82, height: 86)) { ctx in
            ctx.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor)
            ctx.fillEllipse(in: CGRect(x: 20, y: 68, width: 42, height: 12))

            // 身體盔甲
            let armorColor = isReinforcement
                ? UIColor(red: 0.84, green: 0.56, blue: 0.16, alpha: 1)
                : UIColor(red: 0.54, green: 0.42, blue: 0.34, alpha: 1)
            fillRoundedRect(ctx, rect: CGRect(x: 27, y: 44, width: 28, height: 26), radius: 8, fill: armorColor, stroke: .inkOutline, lineWidth: 2.5)

            // 頭部與頭盔
            fillCircle(ctx, center: CGPoint(x: 41, y: 31), radius: 15, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.5)
            // 頭盔
            let helmetPath = UIBezierPath(arcCenter: CGPoint(x: 41, y: 27), radius: 16, startAngle: .pi, endAngle: 0, clockwise: true)
            helmetPath.close()
            ctx.addPath(helmetPath.cgPath)
            ctx.setFillColor(UIColor(red: 0.68, green: 0.72, blue: 0.76, alpha: 1).cgColor)
            ctx.fillPath()
            ctx.addPath(helmetPath.cgPath)
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(2.5)
            ctx.strokePath()

            // 紅纓
            fillCircle(ctx, center: CGPoint(x: 41, y: 11), radius: 5, fill: UIColor(red: 0.85, green: 0.20, blue: 0.16, alpha: 1), stroke: .inkOutline, lineWidth: 2)

            // 可愛五官
            fillCircle(ctx, center: CGPoint(x: 36, y: 32), radius: 2.2, fill: .inkOutline)
            fillCircle(ctx, center: CGPoint(x: 46, y: 32), radius: 2.2, fill: .inkOutline)

            // 左手圓盾
            fillCircle(ctx, center: CGPoint(x: 22, y: 54), radius: 13, fill: UIColor(red: 0.65, green: 0.45, blue: 0.28, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            fillCircle(ctx, center: CGPoint(x: 22, y: 54), radius: 6, fill: UIColor(red: 0.88, green: 0.72, blue: 0.32, alpha: 1), stroke: .inkOutline, lineWidth: 1.8)

            // 右手小短劍
            ctx.saveGState()
            ctx.translateBy(x: 60, y: 52)
            ctx.rotate(by: -0.45)
            fillRoundedRect(ctx, rect: CGRect(x: -3, y: -18, width: 6, height: 22), radius: 2, fill: UIColor(red: 0.84, green: 0.88, blue: 0.92, alpha: 1), stroke: .inkOutline, lineWidth: 2)
            fillRoundedRect(ctx, rect: CGRect(x: -7, y: 2, width: 14, height: 4), radius: 2, fill: .goldAccent, stroke: .inkOutline, lineWidth: 1.8)
            ctx.restoreGState()
        }

        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    // MARK: - Pad & Projectile Textures

    func towerPadTexture() -> SKTexture {
        let key = "tower_pad_stone"
        if let cached = cache[key] { return cached }

        let image = render(size: CGSize(width: 148, height: 108)) { ctx in
            // 柔光外暈
            ctx.setFillColor(UIColor(red: 1.0, green: 0.96, blue: 0.72, alpha: 0.34).cgColor)
            ctx.fillEllipse(in: CGRect(x: 4, y: 8, width: 140, height: 92))

            // 石台基座厚邊
            ctx.setFillColor(UIColor(red: 0.56, green: 0.52, blue: 0.46, alpha: 1).cgColor)
            ctx.fillEllipse(in: CGRect(x: 12, y: 20, width: 124, height: 74))
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(3)
            ctx.strokeEllipse(in: CGRect(x: 12, y: 20, width: 124, height: 74))

            // 石台頂面
            ctx.setFillColor(UIColor(red: 0.86, green: 0.80, blue: 0.67, alpha: 1).cgColor)
            ctx.fillEllipse(in: CGRect(x: 14, y: 14, width: 120, height: 70))
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(2.6)
            ctx.strokeEllipse(in: CGRect(x: 14, y: 14, width: 120, height: 70))

            // 內圈雲紋雕環
            ctx.setStrokeColor(UIColor(red: 0.62, green: 0.54, blue: 0.40, alpha: 0.85).cgColor)
            ctx.setLineWidth(2.2)
            ctx.strokeEllipse(in: CGRect(x: 32, y: 24, width: 84, height: 50))
            ctx.strokeEllipse(in: CGRect(x: 50, y: 34, width: 48, height: 30))
        }

        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    func arrowTexture(isRepeatingCrossbow: Bool) -> SKTexture {
        let key = isRepeatingCrossbow ? "proj_zhuge_bolt" : "proj_arrow"
        if let cached = cache[key] { return cached }

        let image = render(size: CGSize(width: 44, height: 14)) { ctx in
            let shaftColor = isRepeatingCrossbow ? UIColor.goldAccent : UIColor(red: 0.55, green: 0.35, blue: 0.18, alpha: 1)
            fillRoundedRect(ctx, rect: CGRect(x: 6, y: 5, width: 28, height: 4), radius: 2, fill: shaftColor, stroke: .inkOutline, lineWidth: 1.5)

            // 箭頭
            let head = UIBezierPath()
            head.move(to: CGPoint(x: 42, y: 7))
            head.addLine(to: CGPoint(x: 31, y: 2))
            head.addLine(to: CGPoint(x: 31, y: 12))
            head.close()
            ctx.addPath(head.cgPath)
            ctx.setFillColor((isRepeatingCrossbow ? UIColor(red: 1.0, green: 0.90, blue: 0.45, alpha: 1) : UIColor(white: 0.85, alpha: 1)).cgColor)
            ctx.fillPath()
            ctx.addPath(head.cgPath)
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(1.5)
            ctx.strokePath()

            // 箭羽
            fillRoundedRect(ctx, rect: CGRect(x: 2, y: 3, width: 8, height: 8), radius: 2, fill: UIColor(red: 0.92, green: 0.25, blue: 0.20, alpha: 1), stroke: .inkOutline, lineWidth: 1.2)
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    func boulderTexture(isFlaming: Bool) -> SKTexture {
        let key = isFlaming ? "proj_flaming_boulder" : "proj_boulder"
        if let cached = cache[key] { return cached }

        let size: CGSize = isFlaming ? CGSize(width: 78, height: 78) : CGSize(width: 36, height: 36)
        let image = render(size: size) { ctx in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            if isFlaming {
                fillCircle(ctx, center: center, radius: 34, fill: UIColor(red: 1.0, green: 0.45, blue: 0.12, alpha: 0.55))
                fillCircle(ctx, center: center, radius: 26, fill: UIColor(red: 1.0, green: 0.72, blue: 0.18, alpha: 0.8))
            }
            let r: CGFloat = isFlaming ? 20 : 14
            fillCircle(ctx, center: center, radius: r, fill: UIColor(red: 0.48, green: 0.45, blue: 0.42, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            fillCircle(ctx, center: CGPoint(x: center.x - r * 0.25, y: center.y - r * 0.25), radius: r * 0.32, fill: UIColor(red: 0.68, green: 0.65, blue: 0.60, alpha: 1))
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    func frostOrbTexture() -> SKTexture {
        let key = "proj_frost_orb"
        if let cached = cache[key] { return cached }

        let image = render(size: CGSize(width: 36, height: 36)) { ctx in
            fillCircle(ctx, center: CGPoint(x: 18, y: 18), radius: 15, fill: UIColor(red: 0.46, green: 0.86, blue: 1.0, alpha: 0.45))
            fillCircle(ctx, center: CGPoint(x: 18, y: 18), radius: 10, fill: UIColor(red: 0.65, green: 0.93, blue: 1.0, alpha: 1), stroke: UIColor(red: 0.15, green: 0.48, blue: 0.72, alpha: 1), lineWidth: 2.2)
            fillCircle(ctx, center: CGPoint(x: 15, y: 15), radius: 3.5, fill: .white)
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    // MARK: - Private Tower Drawing

    private func drawArrowTower(in ctx: CGContext, level: Int) {
        if level >= 3 {
            // Lv3 諸葛連弩（石砌碉樓 + 金色連弩機括）
            fillRoundedRect(ctx, rect: CGRect(x: 24, y: 66, width: 92, height: 62), radius: 8, fill: UIColor(red: 0.76, green: 0.69, blue: 0.58, alpha: 1), stroke: .inkOutline, lineWidth: 3)
            // 城垛
            for i in 0..<4 {
                fillRoundedRect(ctx, rect: CGRect(x: 22 + CGFloat(i) * 25, y: 54, width: 20, height: 16), radius: 3, fill: UIColor(red: 0.84, green: 0.77, blue: 0.66, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            }
            // 拱門
            fillRoundedRect(ctx, rect: CGRect(x: 56, y: 92, width: 28, height: 36), radius: 12, fill: UIColor(red: 0.42, green: 0.28, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            // 頂部大型金色諸葛連弩
            fillRoundedRect(ctx, rect: CGRect(x: 34, y: 32, width: 72, height: 14), radius: 5, fill: .goldAccent, stroke: .inkOutline, lineWidth: 2.5)
            fillRoundedRect(ctx, rect: CGRect(x: 56, y: 18, width: 28, height: 38), radius: 6, fill: UIColor(red: 0.65, green: 0.39, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            // 三枝金矢
            for dx in [-10, 0, 10] {
                fillRoundedRect(ctx, rect: CGRect(x: 68 + CGFloat(dx), y: 8, width: 4, height: 22), radius: 1.5, fill: UIColor(red: 1.0, green: 0.9, blue: 0.42, alpha: 1), stroke: .inkOutline, lineWidth: 1.5)
            }
            return
        }

        // Lv1 箭塔 / Lv2 強弓箭塔（木質箭樓 + Q 版弓手）
        let woodMain = level == 2
            ? UIColor(red: 0.64, green: 0.40, blue: 0.22, alpha: 1)
            : UIColor(red: 0.72, green: 0.49, blue: 0.28, alpha: 1)
        // 四支木柱
        fillRoundedRect(ctx, rect: CGRect(x: 36, y: 66, width: 11, height: 62), radius: 3, fill: woodMain, stroke: .inkOutline, lineWidth: 2.5)
        fillRoundedRect(ctx, rect: CGRect(x: 93, y: 66, width: 11, height: 62), radius: 3, fill: woodMain, stroke: .inkOutline, lineWidth: 2.5)
        // 橫樑與木梯
        fillRoundedRect(ctx, rect: CGRect(x: 34, y: 86, width: 72, height: 9), radius: 3, fill: woodMain, stroke: .inkOutline, lineWidth: 2)
        fillRoundedRect(ctx, rect: CGRect(x: 62, y: 74, width: 16, height: 54), radius: 2, fill: UIColor(red: 0.80, green: 0.60, blue: 0.36, alpha: 1), stroke: .inkOutline, lineWidth: 2)

        // 上層箭台圍欄
        fillRoundedRect(ctx, rect: CGRect(x: 26, y: 46, width: 88, height: 28), radius: 6, fill: woodMain, stroke: .inkOutline, lineWidth: 2.8)
        if level == 2 {
            // 二級強化護盾牌
            fillRoundedRect(ctx, rect: CGRect(x: 36, y: 50, width: 68, height: 18), radius: 4, fill: .goldAccent, stroke: .inkOutline, lineWidth: 2)
        }

        // 塔頂 Q 版弓箭手
        fillCircle(ctx, center: CGPoint(x: 70, y: 31), radius: 14, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.4)
        let cap = UIBezierPath(arcCenter: CGPoint(x: 70, y: 27), radius: 15, startAngle: .pi, endAngle: 0, clockwise: true)
        cap.close()
        ctx.addPath(cap.cgPath)
        ctx.setFillColor(UIColor(red: 0.56, green: 0.62, blue: 0.66, alpha: 1).cgColor)
        ctx.fillPath()
        ctx.addPath(cap.cgPath)
        ctx.setStrokeColor(UIColor.inkOutline.cgColor)
        ctx.setLineWidth(2.4)
        ctx.strokePath()
        fillCircle(ctx, center: CGPoint(x: 68, y: 12), radius: 4.5, fill: UIColor(red: 0.86, green: 0.22, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 1.6)
        // 小弓
        ctx.setStrokeColor(UIColor(red: 0.45, green: 0.24, blue: 0.12, alpha: 1).cgColor)
        ctx.setLineWidth(3)
        ctx.addArc(center: CGPoint(x: 86, y: 38), radius: 13, startAngle: -.pi * 0.4, endAngle: .pi * 0.4, clockwise: false)
        ctx.strokePath()
    }

    private func drawCatapultTower(in ctx: CGContext, level: Int) {
        let stone = level >= 3
            ? UIColor(red: 0.55, green: 0.52, blue: 0.50, alpha: 1)
            : UIColor(red: 0.72, green: 0.70, blue: 0.66, alpha: 1)
        // 石頭基座
        fillRoundedRect(ctx, rect: CGRect(x: 26, y: 70, width: 88, height: 58), radius: 8, fill: stone, stroke: .inkOutline, lineWidth: 3)
        for i in 0..<4 {
            fillRoundedRect(ctx, rect: CGRect(x: 24 + CGFloat(i) * 24, y: 58, width: 19, height: 15), radius: 3, fill: stone, stroke: .inkOutline, lineWidth: 2.4)
        }
        // 木支架與投石臂
        fillRoundedRect(ctx, rect: CGRect(x: 48, y: 34, width: 44, height: 30), radius: 4, fill: UIColor(red: 0.60, green: 0.37, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        ctx.saveGState()
        ctx.translateBy(x: 70, y: 42)
        ctx.rotate(by: -0.52)
        fillRoundedRect(ctx, rect: CGRect(x: -44, y: -5, width: 84, height: 10), radius: 4, fill: UIColor(red: 0.50, green: 0.30, blue: 0.15, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        // 投石巨岩
        let rockColor = level >= 3
            ? UIColor(red: 0.94, green: 0.42, blue: 0.14, alpha: 1)
            : UIColor(red: 0.56, green: 0.54, blue: 0.52, alpha: 1)
        fillCircle(ctx, center: CGPoint(x: -40, y: -4), radius: 13 + CGFloat(level), fill: rockColor, stroke: .inkOutline, lineWidth: 2.5)
        ctx.restoreGState()
    }

    private func drawFrostTower(in ctx: CGContext, level: Int) {
        // 底部冰晶環
        let iceLight = UIColor(red: 0.56, green: 0.89, blue: 1.0, alpha: 1)
        let iceDeep = UIColor(red: 0.20, green: 0.56, blue: 0.80, alpha: 1)
        for xPos in [24.0, 108.0] {
            let crystal = UIBezierPath()
            crystal.move(to: CGPoint(x: xPos, y: 92))
            crystal.addLine(to: CGPoint(x: xPos - 10, y: 122))
            crystal.addLine(to: CGPoint(x: xPos + 10, y: 122))
            crystal.close()
            ctx.addPath(crystal.cgPath)
            ctx.setFillColor(iceLight.cgColor)
            ctx.fillPath()
            ctx.addPath(crystal.cgPath)
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(2.2)
            ctx.strokePath()
        }

        // 古風閣樓塔身
        fillRoundedRect(ctx, rect: CGRect(x: 34, y: 68, width: 72, height: 58), radius: 6, fill: UIColor(red: 0.88, green: 0.92, blue: 0.96, alpha: 1), stroke: .inkOutline, lineWidth: 2.8)
        // 紅木柱與藍瓦飛簷（下層）
        fillRoundedRect(ctx, rect: CGRect(x: 42, y: 74, width: 8, height: 48), radius: 2, fill: UIColor(red: 0.72, green: 0.24, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 1.8)
        fillRoundedRect(ctx, rect: CGRect(x: 90, y: 74, width: 8, height: 48), radius: 2, fill: UIColor(red: 0.72, green: 0.24, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 1.8)

        drawPagodaRoof(ctx, y: 68, width: 108, height: 24, color: iceDeep)
        // 上層小閣
        fillRoundedRect(ctx, rect: CGRect(x: 46, y: 36, width: 48, height: 32), radius: 5, fill: UIColor(red: 0.80, green: 0.90, blue: 0.98, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        drawPagodaRoof(ctx, y: 38, width: 82, height: 22, color: iceDeep)

        // 塔頂發光冰晶寶珠
        fillCircle(ctx, center: CGPoint(x: 70, y: 15), radius: 9 + CGFloat(level), fill: iceLight, stroke: .goldAccent, lineWidth: 2.4)
    }

    private func drawBarracksTower(in ctx: CGContext, level: Int) {
        let wallColor = level >= 3
            ? UIColor(red: 0.72, green: 0.66, blue: 0.58, alpha: 1)
            : UIColor(red: 0.78, green: 0.58, blue: 0.36, alpha: 1)
        let roofColor = level >= 2
            ? UIColor(red: 0.62, green: 0.24, blue: 0.18, alpha: 1)
            : UIColor(red: 0.68, green: 0.44, blue: 0.22, alpha: 1)

        // 營房主體
        fillRoundedRect(ctx, rect: CGRect(x: 24, y: 62, width: 86, height: 64), radius: 6, fill: wallColor, stroke: .inkOutline, lineWidth: 2.8)
        // 營門
        fillRoundedRect(ctx, rect: CGRect(x: 48, y: 84, width: 32, height: 42), radius: 5, fill: UIColor(red: 0.30, green: 0.20, blue: 0.14, alpha: 1), stroke: .inkOutline, lineWidth: 2.4)
        // 屋頂斜瓦
        let roof = UIBezierPath()
        roof.move(to: CGPoint(x: 16, y: 66))
        roof.addLine(to: CGPoint(x: 67, y: 30))
        roof.addLine(to: CGPoint(x: 118, y: 66))
        roof.close()
        ctx.addPath(roof.cgPath)
        ctx.setFillColor(roofColor.cgColor)
        ctx.fillPath()
        ctx.addPath(roof.cgPath)
        ctx.setStrokeColor(UIColor.inkOutline.cgColor)
        ctx.setLineWidth(2.8)
        ctx.strokePath()

        // 右側軍旗
        fillRoundedRect(ctx, rect: CGRect(x: 114, y: 24, width: 5, height: 96), radius: 2, fill: UIColor(red: 0.45, green: 0.28, blue: 0.14, alpha: 1), stroke: .inkOutline, lineWidth: 1.8)
        fillRoundedRect(ctx, rect: CGRect(x: 118, y: 26, width: 18, height: 28), radius: 3, fill: UIColor(red: 0.85, green: 0.22, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2)
        // 門前盾牌裝飾
        fillCircle(ctx, center: CGPoint(x: 34, y: 114), radius: 10, fill: .goldAccent, stroke: .inkOutline, lineWidth: 2)
    }

    private func drawPagodaRoof(_ ctx: CGContext, y: CGFloat, width: CGFloat, height: CGFloat, color: UIColor) {
        let leftX = 70 - width / 2
        let rightX = 70 + width / 2
        let roof = UIBezierPath()
        roof.move(to: CGPoint(x: leftX, y: y))
        roof.addQuadCurve(to: CGPoint(x: 70, y: y - height), controlPoint: CGPoint(x: leftX + width * 0.24, y: y - height * 0.2))
        roof.addQuadCurve(to: CGPoint(x: rightX, y: y), controlPoint: CGPoint(x: rightX - width * 0.24, y: y - height * 0.2))
        roof.close()
        ctx.addPath(roof.cgPath)
        ctx.setFillColor(color.cgColor)
        ctx.fillPath()
        ctx.addPath(roof.cgPath)
        ctx.setStrokeColor(UIColor.inkOutline.cgColor)
        ctx.setLineWidth(2.6)
        ctx.strokePath()
    }

    // MARK: - Private Enemy Drawing

    private func drawShortLegInfantry(in ctx: CGContext) {
        ctx.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor)
        ctx.fillEllipse(in: CGRect(x: 24, y: 76, width: 44, height: 12))
        // 褐色皮甲身軀
        fillRoundedRect(ctx, rect: CGRect(x: 30, y: 48, width: 32, height: 28), radius: 9, fill: UIColor(red: 0.65, green: 0.45, blue: 0.30, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        // 圓頭與頭帶
        fillCircle(ctx, center: CGPoint(x: 46, y: 34), radius: 16, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.5)
        fillRoundedRect(ctx, rect: CGRect(x: 30, y: 21, width: 32, height: 7), radius: 3, fill: UIColor(red: 0.48, green: 0.32, blue: 0.22, alpha: 1), stroke: .inkOutline, lineWidth: 1.8)
        fillCircle(ctx, center: CGPoint(x: 41, y: 35), radius: 2.2, fill: .inkOutline)
        fillCircle(ctx, center: CGPoint(x: 51, y: 35), radius: 2.2, fill: .inkOutline)
        // 木棒
        fillRoundedRect(ctx, rect: CGRect(x: 16, y: 28, width: 10, height: 32), radius: 5, fill: UIColor(red: 0.56, green: 0.35, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2.2)
    }

    private func drawMaskedBandit(in ctx: CGContext) {
        ctx.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor)
        ctx.fillEllipse(in: CGRect(x: 24, y: 76, width: 44, height: 12))
        // 錢袋
        fillCircle(ctx, center: CGPoint(x: 68, y: 58), radius: 13, fill: UIColor(red: 0.72, green: 0.62, blue: 0.44, alpha: 1), stroke: .inkOutline, lineWidth: 2.2)
        // 黑衣夜行裝
        fillRoundedRect(ctx, rect: CGRect(x: 30, y: 46, width: 30, height: 30), radius: 8, fill: UIColor(red: 0.22, green: 0.22, blue: 0.25, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        // 蒙面頭罩
        fillCircle(ctx, center: CGPoint(x: 45, y: 32), radius: 15, fill: UIColor(red: 0.22, green: 0.22, blue: 0.25, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        fillRoundedRect(ctx, rect: CGRect(x: 34, y: 27, width: 22, height: 9), radius: 4, fill: .skinTone)
        fillCircle(ctx, center: CGPoint(x: 40, y: 31), radius: 2.2, fill: .inkOutline)
        fillCircle(ctx, center: CGPoint(x: 50, y: 31), radius: 2.2, fill: .inkOutline)
        // 匕首
        fillRoundedRect(ctx, rect: CGRect(x: 16, y: 44, width: 16, height: 6), radius: 2, fill: UIColor(white: 0.85, alpha: 1), stroke: .inkOutline, lineWidth: 2)
    }

    private func drawHeavyShieldFatty(in ctx: CGContext) {
        ctx.setFillColor(UIColor(white: 0, alpha: 0.25).cgColor)
        ctx.fillEllipse(in: CGRect(x: 14, y: 78, width: 64, height: 14))
        // 圓滾胖身鎧甲
        fillRoundedRect(ctx, rect: CGRect(x: 18, y: 42, width: 48, height: 38), radius: 14, fill: UIColor(red: 0.56, green: 0.46, blue: 0.40, alpha: 1), stroke: .inkOutline, lineWidth: 2.6)
        // 頭與鐵盔
        fillCircle(ctx, center: CGPoint(x: 40, y: 29), radius: 15, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.5)
        let helm = UIBezierPath(arcCenter: CGPoint(x: 40, y: 24), radius: 16, startAngle: .pi, endAngle: 0, clockwise: true)
        helm.close()
        ctx.addPath(helm.cgPath)
        ctx.setFillColor(UIColor(red: 0.62, green: 0.66, blue: 0.70, alpha: 1).cgColor)
        ctx.fillPath()
        ctx.addPath(helm.cgPath)
        ctx.setStrokeColor(UIColor.inkOutline.cgColor)
        ctx.setLineWidth(2.4)
        ctx.strokePath()
        fillCircle(ctx, center: CGPoint(x: 35, y: 30), radius: 2, fill: .inkOutline)
        fillCircle(ctx, center: CGPoint(x: 45, y: 30), radius: 2, fill: .inkOutline)

        // 右側虎頭大盾
        fillRoundedRect(ctx, rect: CGRect(x: 52, y: 38, width: 28, height: 42), radius: 10, fill: UIColor(red: 0.76, green: 0.54, blue: 0.24, alpha: 1), stroke: .inkOutline, lineWidth: 2.8)
        fillCircle(ctx, center: CGPoint(x: 66, y: 58), radius: 9, fill: .goldAccent, stroke: .inkOutline, lineWidth: 2)
    }

    private func drawWoodenHorseCavalry(in ctx: CGContext) {
        ctx.setFillColor(UIColor(white: 0, alpha: 0.22).cgColor)
        ctx.fillEllipse(in: CGRect(x: 14, y: 78, width: 64, height: 13))
        // 木馬身軀
        fillRoundedRect(ctx, rect: CGRect(x: 20, y: 52, width: 48, height: 22), radius: 9, fill: UIColor(red: 0.74, green: 0.50, blue: 0.28, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        // 馬頭
        fillRoundedRect(ctx, rect: CGRect(x: 12, y: 38, width: 18, height: 22), radius: 6, fill: UIColor(red: 0.74, green: 0.50, blue: 0.28, alpha: 1), stroke: .inkOutline, lineWidth: 2.4)
        // 馬腿
        fillRoundedRect(ctx, rect: CGRect(x: 24, y: 70, width: 8, height: 14), radius: 3, fill: UIColor(red: 0.58, green: 0.36, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2)
        fillRoundedRect(ctx, rect: CGRect(x: 54, y: 70, width: 8, height: 14), radius: 3, fill: UIColor(red: 0.58, green: 0.36, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2)
        // 騎兵身體與頭盔
        fillRoundedRect(ctx, rect: CGRect(x: 34, y: 36, width: 24, height: 22), radius: 7, fill: UIColor(red: 0.56, green: 0.60, blue: 0.64, alpha: 1), stroke: .inkOutline, lineWidth: 2.3)
        fillCircle(ctx, center: CGPoint(x: 46, y: 24), radius: 13, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.3)
        fillCircle(ctx, center: CGPoint(x: 46, y: 12), radius: 4, fill: UIColor(red: 0.85, green: 0.22, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 1.6)
        // 紅纓長槍
        fillRoundedRect(ctx, rect: CGRect(x: 10, y: 30, width: 66, height: 4), radius: 2, fill: UIColor(red: 0.50, green: 0.28, blue: 0.14, alpha: 1), stroke: .inkOutline, lineWidth: 1.6)
        fillCircle(ctx, center: CGPoint(x: 16, y: 32), radius: 4.5, fill: UIColor(red: 0.88, green: 0.20, blue: 0.16, alpha: 1))
    }

    private func drawSiegeRamBoss(in ctx: CGContext) {
        ctx.setFillColor(UIColor(white: 0, alpha: 0.30).cgColor)
        ctx.fillEllipse(in: CGRect(x: 12, y: 98, width: 120, height: 22))

        // 煙囪與白煙
        fillRoundedRect(ctx, rect: CGRect(x: 106, y: 24, width: 14, height: 40), radius: 3, fill: UIColor(white: 0.38, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
        fillCircle(ctx, center: CGPoint(x: 118, y: 16), radius: 10, fill: UIColor(white: 0.92, alpha: 0.85))

        // BOSS 駕駛員
        fillRoundedRect(ctx, rect: CGRect(x: 56, y: 36, width: 38, height: 30), radius: 10, fill: UIColor(red: 0.72, green: 0.22, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 2.8)
        fillCircle(ctx, center: CGPoint(x: 75, y: 28), radius: 17, fill: .skinTone, stroke: .inkOutline, lineWidth: 2.6)
        let bossHelm = UIBezierPath(arcCenter: CGPoint(x: 75, y: 22), radius: 18, startAngle: .pi, endAngle: 0, clockwise: true)
        bossHelm.close()
        ctx.addPath(bossHelm.cgPath)
        ctx.setFillColor(UIColor(red: 0.50, green: 0.54, blue: 0.58, alpha: 1).cgColor)
        ctx.fillPath()
        ctx.addPath(bossHelm.cgPath)
        ctx.setStrokeColor(UIColor.inkOutline.cgColor)
        ctx.setLineWidth(2.6)
        ctx.strokePath()
        fillCircle(ctx, center: CGPoint(x: 75, y: 6), radius: 6, fill: UIColor(red: 0.90, green: 0.16, blue: 0.14, alpha: 1), stroke: .inkOutline, lineWidth: 2)
        // 猙獰可愛眉眼
        fillCircle(ctx, center: CGPoint(x: 69, y: 28), radius: 2.4, fill: .inkOutline)
        fillCircle(ctx, center: CGPoint(x: 81, y: 28), radius: 2.4, fill: .inkOutline)

        // 衝車木甲主體
        fillRoundedRect(ctx, rect: CGRect(x: 24, y: 54, width: 102, height: 48), radius: 10, fill: UIColor(red: 0.58, green: 0.36, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 3)
        // 前端尖刺撞角
        for ySpike in [60.0, 74.0, 88.0] {
            let spike = UIBezierPath()
            spike.move(to: CGPoint(x: 8, y: ySpike))
            spike.addLine(to: CGPoint(x: 26, y: ySpike - 7))
            spike.addLine(to: CGPoint(x: 26, y: ySpike + 7))
            spike.close()
            ctx.addPath(spike.cgPath)
            ctx.setFillColor(UIColor(red: 0.78, green: 0.80, blue: 0.84, alpha: 1).cgColor)
            ctx.fillPath()
            ctx.addPath(spike.cgPath)
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(2.2)
            ctx.strokePath()
        }
        // 大木輪
        for wheelX in [44.0, 104.0] {
            fillCircle(ctx, center: CGPoint(x: wheelX, y: 102), radius: 16, fill: UIColor(red: 0.46, green: 0.28, blue: 0.14, alpha: 1), stroke: .inkOutline, lineWidth: 3)
            fillCircle(ctx, center: CGPoint(x: wheelX, y: 102), radius: 6, fill: .goldAccent, stroke: .inkOutline, lineWidth: 2)
        }
    }

    // MARK: - Drawing Helpers

    private func render(size: CGSize, draw: (CGContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2.0
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            draw(context.cgContext)
        }
    }

    private func fillRoundedRect(
        _ ctx: CGContext,
        rect: CGRect,
        radius: CGFloat,
        fill: UIColor,
        stroke: UIColor? = nil,
        lineWidth: CGFloat = 2
    ) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath
        ctx.addPath(path)
        ctx.setFillColor(fill.cgColor)
        ctx.fillPath()
        if let stroke {
            ctx.addPath(path)
            ctx.setStrokeColor(stroke.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.strokePath()
        }
    }

    private func fillCircle(
        _ ctx: CGContext,
        center: CGPoint,
        radius: CGFloat,
        fill: UIColor,
        stroke: UIColor? = nil,
        lineWidth: CGFloat = 2
    ) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        ctx.setFillColor(fill.cgColor)
        ctx.fillEllipse(in: rect)
        if let stroke {
            ctx.setStrokeColor(stroke.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.strokeEllipse(in: rect)
        }
    }
}

private extension UIColor {
    static let inkOutline = UIColor(red: 0.26, green: 0.17, blue: 0.12, alpha: 1.0)
    static let skinTone = UIColor(red: 0.99, green: 0.85, blue: 0.74, alpha: 1.0)
    static let goldAccent = UIColor(red: 0.96, green: 0.78, blue: 0.26, alpha: 1.0)
}
