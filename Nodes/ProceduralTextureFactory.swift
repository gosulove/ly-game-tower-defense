import SpriteKit
import UIKit

/// 遊戲貼圖管理工廠：
/// 角色、防禦塔、敵軍、小盾兵與地圖全面改用 Assets.xcassets 中的高清 Q 版手繪透明素材；
/// 僅保留輕量投射物（箭矢、火石、冰球）的高清繪製快取。
final class ProceduralTextureFactory {
    static let shared = ProceduralTextureFactory()

    private var cache: [String: SKTexture] = [:]

    private init() {}

    // MARK: - Hand-Drawn HD Asset Textures

    func mapTexture() -> SKTexture {
        namedTexture("bg_level1_bamboo")
    }

    func towerTexture(type: TowerType, level: Int) -> SKTexture {
        namedTexture(type.assetName(for: level))
    }

    func enemyTexture(type: EnemyType) -> SKTexture {
        namedTexture(type.assetName)
    }

    func soldierTexture(isReinforcement: Bool) -> SKTexture {
        namedTexture("soldier_idle")
    }

    // MARK: - Multi-Frame Sprite Sheet Sequences

    func soldierIdleTexture() -> SKTexture {
        namedTexture("soldier_idle")
    }

    func soldierWalkTextures() -> [SKTexture] {
        (1...4).map { namedTexture("soldier_walk_\($0)") }
    }

    func soldierAttackTextures() -> [SKTexture] {
        (1...3).map { namedTexture("soldier_attack_\($0)") }
    }

    func enemyIdleTexture(type: EnemyType) -> SKTexture {
        switch type {
        case .shortLegInfantry:
            return namedTexture("enemy_infantry_idle")
        case .maskedBandit:
            return namedTexture("enemy_ninja_idle")
        default:
            return enemyTexture(type: type)
        }
    }

    func enemyWalkTextures(type: EnemyType) -> [SKTexture]? {
        switch type {
        case .shortLegInfantry:
            return (1...4).map { namedTexture("enemy_infantry_walk_\($0)") }
        case .maskedBandit:
            return (1...4).map { namedTexture("enemy_ninja_walk_\($0)") }
        default:
            return nil
        }
    }

    func enemyAttackTextures(type: EnemyType) -> [SKTexture]? {
        switch type {
        case .shortLegInfantry:
            return (1...3).map { namedTexture("enemy_infantry_attack_\($0)") }
        case .maskedBandit:
            return (1...3).map { namedTexture("enemy_ninja_attack_\($0)") }
        default:
            return nil
        }
    }

    func namedTexture(_ name: String) -> SKTexture {
        if let cached = cache[name] { return cached }
        let texture = SKTexture(imageNamed: name)
        texture.filteringMode = .linear
        cache[name] = texture
        return texture
    }

    /// 依原圖比例縮放至指定最大邊長，避免高清手繪圖變形
    func fittedSize(for texture: SKTexture, maxWidth: CGFloat, maxHeight: CGFloat) -> CGSize {
        let raw = texture.size()
        guard raw.width > 1, raw.height > 1 else {
            return CGSize(width: maxWidth, height: maxHeight)
        }
        let scale = min(maxWidth / raw.width, maxHeight / raw.height)
        return CGSize(width: raw.width * scale, height: raw.height * scale)
    }

    // MARK: - Lightweight Projectile Textures

    func arrowTexture(isRepeatingCrossbow: Bool) -> SKTexture {
        let key = isRepeatingCrossbow ? "proj_zhuge_bolt" : "proj_arrow"
        if let cached = cache[key] { return cached }

        let image = render(size: CGSize(width: 44, height: 14)) { ctx in
            let shaftColor = isRepeatingCrossbow
                ? UIColor(red: 0.98, green: 0.80, blue: 0.24, alpha: 1)
                : UIColor(red: 0.56, green: 0.36, blue: 0.18, alpha: 1)
            fillRoundedRect(ctx, rect: CGRect(x: 6, y: 5, width: 28, height: 4), radius: 2, fill: shaftColor, stroke: .inkOutline, lineWidth: 1.5)

            let head = UIBezierPath()
            head.move(to: CGPoint(x: 42, y: 7))
            head.addLine(to: CGPoint(x: 31, y: 2))
            head.addLine(to: CGPoint(x: 31, y: 12))
            head.close()
            ctx.addPath(head.cgPath)
            ctx.setFillColor((isRepeatingCrossbow ? UIColor(red: 1.0, green: 0.92, blue: 0.48, alpha: 1) : UIColor(white: 0.88, alpha: 1)).cgColor)
            ctx.fillPath()
            ctx.addPath(head.cgPath)
            ctx.setStrokeColor(UIColor.inkOutline.cgColor)
            ctx.setLineWidth(1.5)
            ctx.strokePath()

            fillRoundedRect(ctx, rect: CGRect(x: 2, y: 3, width: 8, height: 8), radius: 2, fill: UIColor(red: 0.90, green: 0.24, blue: 0.18, alpha: 1), stroke: .inkOutline, lineWidth: 1.2)
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    func boulderTexture(isFlaming: Bool) -> SKTexture {
        let key = isFlaming ? "proj_flaming_boulder" : "proj_boulder"
        if let cached = cache[key] { return cached }

        let size: CGSize = isFlaming ? CGSize(width: 84, height: 84) : CGSize(width: 38, height: 38)
        let image = render(size: size) { ctx in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            if isFlaming {
                fillCircle(ctx, center: center, radius: 37, fill: UIColor(red: 1.0, green: 0.42, blue: 0.10, alpha: 0.52))
                fillCircle(ctx, center: center, radius: 28, fill: UIColor(red: 1.0, green: 0.72, blue: 0.18, alpha: 0.82))
            }
            let r: CGFloat = isFlaming ? 22 : 15
            fillCircle(ctx, center: center, radius: r, fill: UIColor(red: 0.48, green: 0.44, blue: 0.40, alpha: 1), stroke: .inkOutline, lineWidth: 2.5)
            fillCircle(ctx, center: CGPoint(x: center.x - r * 0.26, y: center.y - r * 0.26), radius: r * 0.32, fill: UIColor(red: 0.68, green: 0.64, blue: 0.58, alpha: 1))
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
            fillCircle(ctx, center: CGPoint(x: 18, y: 18), radius: 10, fill: UIColor(red: 0.68, green: 0.94, blue: 1.0, alpha: 1), stroke: UIColor(red: 0.15, green: 0.48, blue: 0.74, alpha: 1), lineWidth: 2.2)
            fillCircle(ctx, center: CGPoint(x: 15, y: 15), radius: 3.5, fill: .white)
        }
        let texture = SKTexture(image: image)
        cache[key] = texture
        return texture
    }

    // MARK: - Private Render Helpers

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
}
