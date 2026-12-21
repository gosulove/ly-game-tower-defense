import SwiftUI

/// 首次啟動創角與命名畫面
/// - 全屏背景鎖定（含忽略鍵盤與安全區），杜絕上下白邊與鍵盤彈出頂飛頁面
/// - 男/女將軍卡片嚴格等寬等高，木質底座與名字標籤始終對齊同一水平線
struct CharacterCreateView: View {
    @ObservedObject var profileStore: PlayerProfileStore
    let onComplete: () -> Void

    @State private var commanderName: String = ""
    @State private var selectedGender: GeneralGender = .male
    @FocusState private var isNameFocused: Bool

    var body: some View {
        ZStack {
            // 1. 獨立全屏背景層：「雲海仙山·軍師營帳」高清豎屏原圖，頂部對齊鋪滿且忽略鍵盤與安全區，杜絕過度裁切與鍵盤頂飛露白
            GeometryReader { bgGeo in
                Image("bg_character_create")
                    .resizable()
                    .scaledToFill()
                    .frame(width: bgGeo.size.width, height: bgGeo.size.height, alignment: .top)
                    .clipped()
            }
            .ignoresSafeArea(.all)

            // 2. 前景互動層：忽略鍵盤頂升，保留頂部完整軍師營帳、兩側望樓、帥旗與松桃樹，將操作 UI 緊湊居中落於中下部石台區
            GeometryReader { geo in
                let cardHeight = min(224, max(176, geo.size.height * 0.275))

                VStack(spacing: 0) {
                    // 頂部景觀保留區：確保軍師營帳大殿、兩側哨塔望樓、帥旗與前景松桃樹完整可見
                    Spacer(minLength: max(180, geo.size.height * 0.44))

                    // 統一緊湊居中操作主體（輸入框 + 等高男女將軍卡 + 開啟征程按鈕）
                    VStack(spacing: 10) {
                        nameInputBar
                            .padding(.horizontal, 22)

                        // 男將軍 / 女將軍 嚴格等寬等高卡片列（木台與名字標籤絕對水平對齊）
                        HStack(alignment: .bottom, spacing: 12) {
                            generalSelectionCard(.male, cardHeight: cardHeight)
                            generalSelectionCard(.female, cardHeight: cardHeight)
                        }
                        .padding(.horizontal, 18)

                        Button {
                            isNameFocused = false
                            SoundManager.shared.play(.towerUpgrade)
                            profileStore.createProfile(name: commanderName, gender: selectedGender)
                            onComplete()
                        } label: {
                            Text("開啟征程")
                                .tracking(2)
                                .frame(minWidth: 216)
                        }
                        .buttonStyle(OrnatePrimaryButtonStyle())
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: 460)

                    Spacer(minLength: max(14, geo.size.height * 0.04))
                }
                .padding(.bottom, max(8, geo.safeAreaInsets.bottom * 0.35))
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isNameFocused = false
        }
        .onAppear {
            if let existing = profileStore.profile {
                commanderName = existing.name
                selectedGender = existing.gender
            }
        }
    }

    // MARK: - Name Input Bar

    private var nameInputBar: some View {
        HStack(spacing: 8) {
            TextField(
                "",
                text: $commanderName,
                prompt: Text("輸入主公名號...")
                    .foregroundColor(AncientTheme.woodMedium.opacity(0.75))
            )
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundColor(AncientTheme.inkBrown)
            .focused($isNameFocused)
            .submitLabel(.done)
            .onSubmit {
                isNameFocused = false
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AncientTheme.parchmentMid.opacity(0.68))
            )

            // 右側毛筆隨機命名按鈕
            Button {
                SoundManager.shared.play(.towerBuild)
                commanderName = PlayerProfileStore.randomCommanderName(for: selectedGender)
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AncientTheme.goldBright, AncientTheme.woodLight],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(AncientTheme.woodDark, lineWidth: 2)
                        )
                    Image(systemName: "paintbrush.pointed.fill")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(AncientTheme.inkBrown)
                }
                .frame(width: 44, height: 42)
            }
            .accessibilityLabel("隨機產生主公名號")
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(AncientTheme.parchmentLight.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .strokeBorder(AncientTheme.woodMedium, lineWidth: 3)
                )
                .shadow(color: AncientTheme.inkBrown.opacity(0.28), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - Equal-Size General Pedestal Card

    private func generalSelectionCard(_ gender: GeneralGender, cardHeight: CGFloat) -> some View {
        let isSelected = selectedGender == gender
        let badgeHeight: CGFloat = 24
        let nameplateHeight: CGFloat = 32
        let stageHeight = max(104, cardHeight - badgeHeight - nameplateHeight - 28)
        let heroHeight = max(86, stageHeight - 14)

        return Button {
            SoundManager.shared.play(.towerBuild)
            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                selectedGender = gender
            }
        } label: {
            VStack(spacing: 6) {
                // 1. 固定高度特性標籤（攻守兼備 / 迅捷破敵）
                HStack(spacing: 4) {
                    Image(systemName: gender == .male ? "shield.fill" : "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AncientTheme.goldBright)
                    Text(gender.traitBadge)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AncientTheme.parchmentLight)
                }
                .padding(.horizontal, 10)
                .frame(height: badgeHeight)
                .background(
                    Capsule()
                        .fill(AncientTheme.woodMedium)
                        .overlay(Capsule().stroke(AncientTheme.goldBright.opacity(0.8), lineWidth: 1.5))
                )

                // 2. 固定高度角色立繪與底座區（底部木台絕對水平對齊）
                ZStack(alignment: .bottom) {
                    if isSelected {
                        Ellipse()
                            .fill(
                                RadialGradient(
                                    colors: [AncientTheme.goldBright.opacity(0.58), .clear],
                                    center: .center,
                                    startRadius: 6,
                                    endRadius: 68
                                )
                            )
                            .frame(height: stageHeight * 0.84)
                            .offset(y: -14)
                    }

                    // 固定高度木質底座
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AncientTheme.woodLight, AncientTheme.woodDark],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 30)
                        .overlay(
                            Ellipse()
                                .fill(isSelected ? AncientTheme.goldBright.opacity(0.78) : Color.white.opacity(0.20))
                                .frame(height: 15)
                                .padding(.horizontal, 12)
                                .offset(y: -3)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(isSelected ? AncientTheme.goldBright : AncientTheme.woodDark, lineWidth: 2.2)
                        )

                    // 高清透明立繪（雙側等高、底部貼齊木台）
                    Image(gender.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, minHeight: heroHeight, maxHeight: heroHeight, alignment: .bottom)
                        .shadow(
                            color: isSelected ? AncientTheme.goldBright.opacity(0.60) : AncientTheme.inkBrown.opacity(0.35),
                            radius: isSelected ? 9 : 4,
                            x: 0,
                            y: 3
                        )
                        .scaleEffect(isSelected ? 1.04 : 0.98, anchor: .bottom)
                        .padding(.bottom, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: stageHeight)

                // 3. 固定高度名字標籤（男將軍 / 女將軍 處於同一水平線）
                Text(gender.title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(isSelected ? AncientTheme.vermilionDeep : AncientTheme.inkBrown)
                    .padding(.horizontal, 16)
                    .frame(height: nameplateHeight)
                    .background(
                        Capsule()
                            .fill(isSelected ? AncientTheme.goldBright : AncientTheme.parchmentLight)
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? AncientTheme.vermilion : AncientTheme.woodMedium, lineWidth: 2.2)
                            )
                    )
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: cardHeight, maxHeight: cardHeight)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? AncientTheme.goldBright.opacity(0.22) : Color.black.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(isSelected ? AncientTheme.goldBright : Color.white.opacity(0.22), lineWidth: 2.2)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
