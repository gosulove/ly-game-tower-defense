import SwiftUI

/// 遊戲主流程路由（首次啟動進入創角；再次啟動自動跳過創角直接進入第一關）
struct RootCoordinatorView: View {
    enum Route: Equatable {
        case characterCreate
        case level1Battle
        case campaignMap
    }

    @StateObject private var profileStore = PlayerProfileStore()
    @State private var route: Route = .characterCreate
    @State private var battleInstanceID = UUID()

    var body: some View {
        Group {
            switch route {
            case .characterCreate:
                CharacterCreateView(profileStore: profileStore) {
                    battleInstanceID = UUID()
                    route = .level1Battle
                }

            case .level1Battle:
                if let profile = profileStore.profile {
                    Level1BattleView(
                        playerProfile: profile,
                        onRecordVictory: { stars in
                            profileStore.recordLevel1Victory(
                                stars: stars,
                                rewardGold: Level1Config.victoryRewardGold,
                                rewardBadges: Level1Config.victoryRewardBadges
                            )
                        },
                        onSwitchGeneral: {
                            route = .characterCreate
                        },
                        onReturnToMap: {
                            route = .campaignMap
                        }
                    )
                    .id(battleInstanceID)
                } else {
                    CharacterCreateView(profileStore: profileStore) {
                        battleInstanceID = UUID()
                        route = .level1Battle
                    }
                }

            case .campaignMap:
                CampaignMapView(
                    profileStore: profileStore,
                    onEnterLevel1: {
                        battleInstanceID = UUID()
                        route = .level1Battle
                    },
                    onResetCharacter: {
                        route = .characterCreate
                    }
                )
            }
        }
        .onAppear {
            // 若已有 UserDefaults 存檔，自動跳過創角頁直接進入第一關
            if profileStore.hasCompletedCharacterCreation {
                route = .level1Battle
            } else {
                route = .characterCreate
            }
        }
    }
}

/// 戰役地圖畫面（從第一關點擊「返回地圖」後顯示）
private struct CampaignMapView: View {
    @ObservedObject var profileStore: PlayerProfileStore
    let onEnterLevel1: () -> Void
    let onResetCharacter: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.80, green: 0.90, blue: 0.84),
                    Color(red: 0.72, green: 0.82, blue: 0.54)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // 主公資訊欄
                if let profile = profileStore.profile {
                    HStack(spacing: 12) {
                        GeneralAvatarView(gender: profile.gender, mood: .cheer, size: 54)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("主公：\(profile.name)")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                            Text("\(profile.gender.title) ・ \(profile.gender.traitBadge)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(AncientTheme.woodMedium)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Label("\(profile.totalGold)", systemImage: "dollarsign.circle.fill")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.goldDeep)
                            Label("徽章 \(profile.totalBadges)", systemImage: "rosette")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(AncientTheme.jadeGreen)
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AncientTheme.parchmentLight)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(AncientTheme.goldDeep, lineWidth: 2.5)
                            )
                    )
                    .padding(.horizontal, 18)
                }

                Spacer()

                // 第一關：竹林關口卡片
                VStack(spacing: 14) {
                    Text("萌將塔防・戰役地圖")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(AncientTheme.inkBrown)

                    VStack(spacing: 10) {
                        HStack {
                            Text(Level1Config.levelTitle)
                                .font(.system(size: 20, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                            Spacer()
                            HStack(spacing: 4) {
                                let stars = profileStore.profile?.bestStarsLevel1 ?? 0
                                ForEach(1...3, id: \.self) { idx in
                                    Image(systemName: idx <= stars ? "star.fill" : "star")
                                        .foregroundColor(idx <= stars ? AncientTheme.goldDeep : AncientTheme.woodLight.opacity(0.45))
                                }
                            }
                        }

                        Text("守住竹林山道與跨溪木橋，抵禦 10 波敵軍與首領機關衝車王！")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AncientTheme.woodMedium)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button(action: onEnterLevel1) {
                            Text("出征第一關")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(OrnatePrimaryButtonStyle())
                        .padding(.top, 4)
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(AncientTheme.parchmentLight)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(AncientTheme.woodMedium, lineWidth: 3)
                            )
                            .shadow(color: AncientTheme.inkBrown.opacity(0.25), radius: 8, x: 0, y: 4)
                    )

                    // 後續關卡預告
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundColor(AncientTheme.woodMedium)
                        Text("第二關：古道烽火（後續版本開放）")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AncientTheme.woodMedium)
                        Spacer()
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AncientTheme.parchmentMid.opacity(0.75))
                    )
                }
                .padding(.horizontal, 20)

                Spacer()

                // 重新建立主公角色（便於測試創角流程）
                Button("重新建立主公角色", action: onResetCharacter)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AncientTheme.woodDark.opacity(0.8))
                    .padding(.bottom, 16)
            }
            .padding(.top, 12)
        }
    }
}
