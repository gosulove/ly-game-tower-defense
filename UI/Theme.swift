import SwiftUI

/// 《萌將塔防》古風捲軸配色與共用 UI 元件（全面採用高清 Q 版手繪素材）
enum AncientTheme {
    static let parchmentLight = Color(red: 0.97, green: 0.93, blue: 0.82)
    static let parchmentMid = Color(red: 0.92, green: 0.85, blue: 0.69)
    static let woodLight = Color(red: 0.72, green: 0.49, blue: 0.27)
    static let woodMedium = Color(red: 0.54, green: 0.34, blue: 0.18)
    static let woodDark = Color(red: 0.34, green: 0.20, blue: 0.11)
    static let inkBrown = Color(red: 0.25, green: 0.15, blue: 0.09)
    static let goldBright = Color(red: 0.99, green: 0.83, blue: 0.30)
    static let goldDeep = Color(red: 0.83, green: 0.56, blue: 0.16)
    static let vermilion = Color(red: 0.86, green: 0.26, blue: 0.16)
    static let vermilionDeep = Color(red: 0.66, green: 0.15, blue: 0.10)
    static let jadeGreen = Color(red: 0.26, green: 0.62, blue: 0.48)
    static let frostBlue = Color(red: 0.35, green: 0.78, blue: 0.96)
    static let bambooSky = Color(red: 0.83, green: 0.92, blue: 0.88)
}

/// 古風紅金主按鈕樣式
struct OrnatePrimaryButtonStyle: ButtonStyle {
    var isDestructive: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20, weight: .heavy, design: .rounded))
            .foregroundColor(Color(red: 1.0, green: 0.97, blue: 0.88))
            .shadow(color: AncientTheme.woodDark.opacity(0.8), radius: 1, x: 0, y: 1.5)
            .padding(.horizontal, 28)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isDestructive
                                ? [Color(red: 0.76, green: 0.24, blue: 0.20), AncientTheme.vermilionDeep]
                                : [Color(red: 0.96, green: 0.48, blue: 0.18), AncientTheme.vermilion],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [AncientTheme.goldBright, AncientTheme.goldDeep],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 3.5
                            )
                    )
                    .shadow(color: AncientTheme.inkBrown.opacity(0.35), radius: 5, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 古風木牌次按鈕樣式
struct OrnateWoodButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundColor(AncientTheme.parchmentLight)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [AncientTheme.woodLight, AncientTheme.woodMedium],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(AncientTheme.goldBright.opacity(0.85), lineWidth: 2.5)
                    )
                    .shadow(color: AncientTheme.inkBrown.opacity(0.3), radius: 4, x: 0, y: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 頂部 HUD 紅色戰旗圖示（對應規格：只顯示紅色戰旗 + 1/10，不寫「波次」二字）
struct RedWarBannerIcon: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(AncientTheme.woodDark)
                .frame(width: 3, height: 24)
                .rotationEffect(.degrees(12))
                .offset(x: 4, y: 0)

            Path { path in
                path.move(to: CGPoint(x: 7, y: 3))
                path.addLine(to: CGPoint(x: 24, y: 6))
                path.addLine(to: CGPoint(x: 20, y: 12))
                path.addLine(to: CGPoint(x: 24, y: 18))
                path.addLine(to: CGPoint(x: 6, y: 16))
                path.closeSubpath()
            }
            .fill(AncientTheme.vermilion)
            .overlay(
                Path { path in
                    path.move(to: CGPoint(x: 7, y: 3))
                    path.addLine(to: CGPoint(x: 24, y: 6))
                    path.addLine(to: CGPoint(x: 20, y: 12))
                    path.addLine(to: CGPoint(x: 24, y: 18))
                    path.addLine(to: CGPoint(x: 6, y: 16))
                    path.closeSubpath()
                }
                .stroke(AncientTheme.goldBright, lineWidth: 1.4)
            )
        }
        .frame(width: 26, height: 26)
    }
}

/// 高清手繪主公頭像（使用 hero_male / hero_female 透明 PNG，附帶開戰、焦急、勝利氣氛標記）
struct GeneralAvatarView: View {
    let gender: GeneralGender
    var mood: GeneralMood = .cheer
    var size: CGFloat = 68

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            mood == .anxious ? Color.red.opacity(0.35) : AncientTheme.goldBright.opacity(0.45),
                            AncientTheme.parchmentLight
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: size * 0.55
                    )
                )

            Image(gender.assetName)
                .resizable()
                .scaledToFill()
                .frame(width: size * 1.15, height: size * 1.15, alignment: .top)
                .offset(y: size * 0.12)
                .clipShape(Circle())

            Circle()
                .strokeBorder(
                    mood == .anxious ? AncientTheme.vermilion : AncientTheme.goldDeep,
                    lineWidth: 3
                )

            if mood == .anxious {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: size * 0.24, weight: .bold))
                    .foregroundColor(AncientTheme.vermilion)
                    .padding(3)
                    .background(Circle().fill(Color.white))
                    .offset(x: size * 0.34, y: -size * 0.34)
            } else if mood == .victory {
                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.24, weight: .bold))
                    .foregroundColor(AncientTheme.goldBright)
                    .shadow(color: AncientTheme.woodDark, radius: 1)
                    .offset(x: size * 0.34, y: -size * 0.34)
            }
        }
        .frame(width: size, height: size)
    }
}

/// 高清手繪諸葛亮（萌萌軍師）頭像（使用 advisor_zhuge 透明 PNG，施放主動技能時伴隨搖扇微傾動畫）
struct ZhugeLiangAvatarView: View {
    var isWavingFan: Bool = false
    var size: CGFloat = 68

    @State private var waveTilt: Double = -6

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            isWavingFan ? AncientTheme.goldBright.opacity(0.60) : Color(red: 0.85, green: 0.94, blue: 1.0),
                            AncientTheme.parchmentLight
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: size * 0.56
                    )
                )

            Image("advisor_zhuge")
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.96, height: size * 0.96)
                .rotationEffect(.degrees(isWavingFan ? waveTilt : 0))
                .offset(y: size * 0.04)
                .clipShape(Circle())

            Circle()
                .strokeBorder(isWavingFan ? AncientTheme.goldBright : AncientTheme.jadeGreen, lineWidth: 3)
        }
        .frame(width: size, height: size)
        .onAppear {
            guard isWavingFan else { return }
            withAnimation(.easeInOut(duration: 0.28).repeatForever(autoreverses: true)) {
                waveTilt = 7
            }
        }
    }
}
