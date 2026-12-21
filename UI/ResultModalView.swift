import SwiftUI

/// 第一關結算畫面（對齊 05_level1_victory.jpg：《過關！戰役大捷》與《城門失守》）
struct ResultModalView: View {
    let isVictory: Bool
    let stars: Int
    let currentWave: Int
    let totalWaves: Int
    let defeatedCount: Int
    let remainingLives: Int
    let maxLives: Int
    let onRetry: () -> Void
    let onReturnToMap: () -> Void

    @State private var animateStars = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: isVictory
                    ? [Color(red: 0.97, green: 0.78, blue: 0.56).opacity(0.92), Color(red: 0.70, green: 0.82, blue: 0.50).opacity(0.95)]
                    : [Color(red: 0.24, green: 0.16, blue: 0.14).opacity(0.92), Color(red: 0.14, green: 0.12, blue: 0.12).opacity(0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 標題區
                    VStack(spacing: 4) {
                        Text(isVictory ? "過關！" : "城門失守")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: isVictory
                                        ? [Color(red: 1.0, green: 0.96, blue: 0.64), AncientTheme.goldBright]
                                        : [Color(red: 1.0, green: 0.55, blue: 0.45), AncientTheme.vermilion],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: AncientTheme.woodDark, radius: 2, x: 0, y: 3)

                        Text(isVictory ? "戰役大捷" : "戰役惜敗")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(AncientTheme.parchmentLight)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(isVictory ? AncientTheme.vermilion : AncientTheme.woodDark)
                                    .overlay(Capsule().stroke(AncientTheme.goldBright, lineWidth: 2.5))
                            )
                    }
                    .padding(.top, 24)

                    // 1～3 星評級
                    if isVictory {
                        HStack(spacing: 16) {
                            ForEach(1...3, id: \.self) { index in
                                let earned = index <= stars
                                Image(systemName: earned ? "star.fill" : "star")
                                    .font(.system(size: index == 2 ? 56 : 46, weight: .bold))
                                    .foregroundColor(earned ? AncientTheme.goldBright : AncientTheme.woodMedium.opacity(0.45))
                                    .shadow(color: earned ? AncientTheme.goldDeep : .clear, radius: 5, x: 0, y: 3)
                                    .offset(y: index == 2 ? -8 : 0)
                                    .scaleEffect(animateStars ? 1.0 : 0.35)
                                    .animation(
                                        .spring(response: 0.42, dampingFraction: 0.58)
                                            .delay(Double(index) * 0.12),
                                        value: animateStars
                                    )
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 26)
                        .background(
                            Capsule()
                                .fill(AncientTheme.woodMedium.opacity(0.88))
                                .overlay(Capsule().stroke(AncientTheme.goldBright, lineWidth: 2.5))
                        )

                        Text(stars == 3 ? "第一關：竹林關口 完美通關" : "第一關：竹林關口 通關成功")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(AncientTheme.inkBrown)
                    } else {
                        Text("重整防線，調整防禦塔配置再戰竹林關口！")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(AncientTheme.parchmentLight)
                    }

                    // 歡呼角色群像（使用高清透明立繪：男將軍、諸葛亮、女將軍）
                    if isVictory {
                        ZStack(alignment: .topTrailing) {
                            HStack(alignment: .bottom, spacing: 6) {
                                Image("hero_male")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 122)
                                Image("advisor_zhuge")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 108)
                                    .offset(y: -8)
                                Image("hero_female")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 122)
                            }
                            .padding(.top, 18)

                            Text("大獲全勝！")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(Color.white)
                                        .overlay(Capsule().stroke(AncientTheme.inkBrown, lineWidth: 1.8))
                                )
                                .offset(x: 6, y: 0)
                        }
                        .padding(.vertical, 2)
                    }

                    // 戰報捲軸卡片
                    VStack(spacing: 14) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 8) {
                                statRow(label: "防守波次", value: "\(currentWave)/\(totalWaves)")
                                statRow(label: "擊敗敵軍", value: "\(defeatedCount)")
                            }
                            Spacer()
                            VStack(alignment: .leading, spacing: 8) {
                                statRow(label: "城門耐久", value: "\(remainingLives)/\(maxLives)")
                            }
                        }

                        if isVictory {
                            Divider()
                                .background(AncientTheme.woodLight)

                            VStack(spacing: 10) {
                                Text("— 通關獎勵 —")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(AncientTheme.woodMedium)

                                HStack(spacing: 16) {
                                    Image("item_treasure_chest")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 52, height: 52)

                                    HStack(spacing: 5) {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundColor(AncientTheme.goldDeep)
                                        Text("+\(Level1Config.victoryRewardGold)")
                                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                                            .foregroundColor(AncientTheme.inkBrown)
                                    }

                                    HStack(spacing: 5) {
                                        Image(systemName: "rosette")
                                            .font(.system(size: 22))
                                            .foregroundColor(AncientTheme.jadeGreen)
                                        Text("徽章 +\(Level1Config.victoryRewardBadges)")
                                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                                            .foregroundColor(AncientTheme.inkBrown)
                                    }
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(AncientTheme.parchmentMid.opacity(0.75))
                                )
                            }
                        }
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(AncientTheme.parchmentLight)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(AncientTheme.woodMedium, lineWidth: 3)
                            )
                            .shadow(color: AncientTheme.inkBrown.opacity(0.35), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal, 22)

                    // 底部按鈕：重新挑戰 / 返回地圖
                    HStack(spacing: 14) {
                        Button(action: onReturnToMap) {
                            Text("返回地圖")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(OrnateWoodButtonStyle())

                        Button(action: onRetry) {
                            Text("重新挑戰")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(OrnatePrimaryButtonStyle())
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
            }
        }
        .onAppear {
            animateStars = true
        }
    }

    private func statRow(label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Text("\(label)：")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(AncientTheme.woodMedium)
            Text(value)
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AncientTheme.inkBrown)
                .monospacedDigit()
        }
    }
}
