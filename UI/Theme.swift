import SwiftUI

/// 《萌將塔防》古風捲軸配色與共用 UI 元件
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
            // 旗桿
            RoundedRectangle(cornerRadius: 1.5)
                .fill(AncientTheme.woodDark)
                .frame(width: 3, height: 24)
                .rotationEffect(.degrees(12))
                .offset(x: 4, y: 0)

            // 紅底金邊戰旗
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

/// Q 版主公將軍頭像（支援男將軍 / 女將軍與開心、焦急、勝利表情）
struct GeneralAvatarView: View {
    let gender: GeneralGender
    var mood: GeneralMood = .cheer
    var size: CGFloat = 68

    var body: some View {
        ZStack {
            // 背景光環
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            mood == .anxious ? Color.red.opacity(0.35) : AncientTheme.goldBright.opacity(0.45),
                            AncientTheme.parchmentMid
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: size * 0.55
                    )
                )
                .overlay(
                    Circle()
                        .strokeBorder(mood == .anxious ? AncientTheme.vermilion : AncientTheme.goldDeep, lineWidth: 3)
                )

            VStack(spacing: 0) {
                // 頭盔紅纓 / 鳳翅
                ZStack {
                    if gender == .male {
                        Capsule()
                            .fill(AncientTheme.vermilion)
                            .frame(width: size * 0.22, height: size * 0.20)
                            .offset(y: -size * 0.24)
                    } else {
                        HStack(spacing: size * 0.34) {
                            Capsule()
                                .fill(Color.white)
                                .frame(width: size * 0.14, height: size * 0.24)
                                .rotationEffect(.degrees(-28))
                            Capsule()
                                .fill(Color.white)
                                .frame(width: size * 0.14, height: size * 0.24)
                                .rotationEffect(.degrees(28))
                        }
                        .offset(y: -size * 0.14)
                    }

                    // 頭盔頂
                    Circle()
                        .trim(from: 0.5, to: 1.0)
                        .fill(gender == .male
                              ? Color(red: 0.66, green: 0.72, blue: 0.77)
                              : AncientTheme.vermilion)
                        .frame(width: size * 0.62, height: size * 0.58)
                        .overlay(
                            Circle()
                                .trim(from: 0.5, to: 1.0)
                                .stroke(AncientTheme.goldBright, lineWidth: 2)
                        )
                        .offset(y: size * 0.04)

                    // 臉蛋
                    Circle()
                        .fill(Color(red: 1.0, green: 0.87, blue: 0.76))
                        .frame(width: size * 0.48, height: size * 0.44)
                        .offset(y: size * 0.08)

                    // 表情五官
                    VStack(spacing: size * 0.05) {
                        HStack(spacing: size * 0.13) {
                            eyeView
                            eyeView
                        }
                        mouthView
                    }
                    .offset(y: size * 0.10)

                    // 焦急汗滴
                    if mood == .anxious {
                        Image(systemName: "drop.fill")
                            .font(.system(size: size * 0.16))
                            .foregroundColor(AncientTheme.frostBlue)
                            .offset(x: size * 0.24, y: -size * 0.02)
                    }
                }
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var eyeView: some View {
        switch mood {
        case .victory:
            Text("^")
                .font(.system(size: size * 0.16, weight: .black))
                .foregroundColor(AncientTheme.inkBrown)
        case .anxious:
            Circle()
                .fill(AncientTheme.inkBrown)
                .frame(width: size * 0.09, height: size * 0.09)
        case .cheer:
            Circle()
                .fill(AncientTheme.inkBrown)
                .frame(width: size * 0.08, height: size * 0.08)
        }
    }

    @ViewBuilder
    private var mouthView: some View {
        switch mood {
        case .anxious:
            Capsule()
                .fill(AncientTheme.vermilion)
                .frame(width: size * 0.12, height: size * 0.07)
        case .victory, .cheer:
            Capsule()
                .fill(AncientTheme.vermilion.opacity(0.85))
                .frame(width: size * 0.14, height: size * 0.06)
        }
    }
}

/// 諸葛亮（萌萌軍師）頭像 + 揮羽扇動態
struct ZhugeLiangAvatarView: View {
    var isWavingFan: Bool = false
    var size: CGFloat = 68

    @State private var fanAngle: Double = -18

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.85, green: 0.94, blue: 1.0), AncientTheme.parchmentLight],
                        center: .center,
                        startRadius: 4,
                        endRadius: size * 0.55
                    )
                )
                .overlay(
                    Circle()
                        .strokeBorder(AncientTheme.jadeGreen, lineWidth: 3)
                )

            // 綸巾（藍色古風軍師帽）
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.28, green: 0.44, blue: 0.62))
                    .frame(width: size * 0.46, height: size * 0.24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(AncientTheme.goldBright, lineWidth: 1.5)
                    )
                    .offset(y: size * 0.04)

                // 微笑臉龐與小鬍子
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.87, blue: 0.76))
                        .frame(width: size * 0.46, height: size * 0.44)

                    VStack(spacing: size * 0.04) {
                        HStack(spacing: size * 0.12) {
                            Circle().fill(AncientTheme.inkBrown).frame(width: size * 0.07, height: size * 0.07)
                            Circle().fill(AncientTheme.inkBrown).frame(width: size * 0.07, height: size * 0.07)
                        }
                        // 小鬍鬚
                        Capsule()
                            .fill(AncientTheme.inkBrown)
                            .frame(width: size * 0.14, height: size * 0.04)
                    }
                }
            }

            // 羽扇（釋放技能時揮動閃現）
            Image(systemName: "leaf.fill")
                .font(.system(size: size * 0.30, weight: .bold))
                .foregroundColor(.white)
                .shadow(color: AncientTheme.goldDeep.opacity(0.8), radius: 2, x: 0, y: 1)
                .rotationEffect(.degrees(isWavingFan ? fanAngle : -12), anchor: .bottomLeading)
                .offset(x: size * 0.28, y: size * 0.08)
                .onAppear {
                    guard isWavingFan else { return }
                    withAnimation(.easeInOut(duration: 0.25).repeatForever(autoreverses: true)) {
                        fanAngle = 24
                    }
                }
        }
        .frame(width: size, height: size)
    }
}
