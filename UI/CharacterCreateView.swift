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
            // 1. 獨立全屏背景層：「雲海仙山·軍師營帳」同時忽略安全區與鍵盤，滿屏無白底且永不頂飛
            GeometryReader { bgGeo in
                Image("bg_character_create")
                    .resizable()
                    .scaledToFill()
                    .frame(width: bgGeo.size.width, height: bgGeo.size.height)
                    .clipped()
            }
            .ignoresSafeArea(.all)

            // 2. 前景互動層：忽略鍵盤頂升，將名號輸入框、等高將軍卡片與開啟征程穩落於下方石台區域
            GeometryReader { geo in
                let cardHeight = min(278, max(224, geo.size.height * 0.345))

                VStack(spacing: 0) {
                    // 上方雲海仙山與軍師營帳完整露出區，拉開絕佳層次感
                    Spacer()
                        .frame(height: max(220, geo.size.height * 0.355))

                    // 主公名號輸入框 + 右側毛筆隨機命名按鈕
                    nameInputBar
                        .padding(.horizontal, 24)
                        .padding(.bottom, 12)

                    // 男將軍 / 女將軍 嚴格等寬等高卡片列（穩落於石台中央，木台與名牌絕對水平對齊）
                    HStack(alignment: .bottom, spacing: 14) {
                        generalSelectionCard(.male, cardHeight: cardHeight)
                        generalSelectionCard(.female, cardHeight: cardHeight)
                    }
                    .padding(.horizontal, 18)

                    Spacer(minLength: 10)

                    // 底部「開啟征程」主按鈕（落於石台階梯正中）
                    Button {
                        isNameFocused = false
                        SoundManager.shared.play(.towerUpgrade)
                        profileStore.createProfile(name: commanderName, gender: selectedGender)
                        onComplete()
                    } label: {
                        Text("開啟征程")
                            .tracking(2)
                            .frame(minWidth: 220)
                    }
                    .buttonStyle(OrnatePrimaryButtonStyle())
                    .padding(.bottom, max(20, geo.safeAreaInsets.bottom + 10))
                }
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
        HStack(spacing: 10) {
            TextField(
                "",
                text: $commanderName,
                prompt: Text("輸入主公名號...")
                    .foregroundColor(AncientTheme.woodMedium.opacity(0.75))
            )
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .foregroundColor(AncientTheme.inkBrown)
            .focused($isNameFocused)
            .submitLabel(.done)
            .onSubmit {
                isNameFocused = false
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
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
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AncientTheme.inkBrown)
                }
                .frame(width: 48, height: 46)
            }
            .accessibilityLabel("隨機產生主公名號")
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AncientTheme.parchmentLight.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(AncientTheme.woodMedium, lineWidth: 3)
                )
                .shadow(color: AncientTheme.inkBrown.opacity(0.28), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - Equal-Size General Pedestal Card

    private func generalSelectionCard(_ gender: GeneralGender, cardHeight: CGFloat) -> some View {
        let isSelected = selectedGender == gender
        let badgeHeight: CGFloat = 28
        let nameplateHeight: CGFloat = 36
        let stageHeight = max(144, cardHeight - badgeHeight - nameplateHeight - 34)
        let heroHeight = max(116, stageHeight - 22)

        return Button {
            SoundManager.shared.play(.towerBuild)
            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                selectedGender = gender
            }
        } label: {
            VStack(spacing: 8) {
                // 1. 固定高度特性標籤（攻守兼備 / 迅捷破敵）
                HStack(spacing: 5) {
                    Image(systemName: gender == .male ? "shield.fill" : "bolt.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AncientTheme.goldBright)
                    Text(gender.traitBadge)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AncientTheme.parchmentLight)
                }
                .padding(.horizontal, 12)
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
                                    startRadius: 8,
                                    endRadius: 82
                                )
                            )
                            .frame(height: stageHeight * 0.82)
                            .offset(y: -18)
                    }

                    // 固定高度木質底座
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AncientTheme.woodLight, AncientTheme.woodDark],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 36)
                        .overlay(
                            Ellipse()
                                .fill(isSelected ? AncientTheme.goldBright.opacity(0.78) : Color.white.opacity(0.20))
                                .frame(height: 18)
                                .padding(.horizontal, 14)
                                .offset(y: -4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isSelected ? AncientTheme.goldBright : AncientTheme.woodDark, lineWidth: 2.5)
                        )

                    // 高清透明立繪（雙側等高、底部貼齊木台）
                    Image(gender.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, minHeight: heroHeight, maxHeight: heroHeight, alignment: .bottom)
                        .shadow(
                            color: isSelected ? AncientTheme.goldBright.opacity(0.60) : AncientTheme.inkBrown.opacity(0.35),
                            radius: isSelected ? 10 : 4,
                            x: 0,
                            y: 4
                        )
                        .scaleEffect(isSelected ? 1.04 : 0.98, anchor: .bottom)
                        .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity)
                .frame(height: stageHeight)

                // 3. 固定高度名字標籤（男將軍 / 女將軍 處於同一水平線）
                Text(gender.title)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(isSelected ? AncientTheme.vermilionDeep : AncientTheme.inkBrown)
                    .padding(.horizontal, 18)
                    .frame(height: nameplateHeight)
                    .background(
                        Capsule()
                            .fill(isSelected ? AncientTheme.goldBright : AncientTheme.parchmentLight)
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? AncientTheme.vermilion : AncientTheme.woodMedium, lineWidth: 2.5)
                            )
                    )
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: cardHeight, maxHeight: cardHeight)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isSelected ? AncientTheme.goldBright.opacity(0.22) : Color.black.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(isSelected ? AncientTheme.goldBright : Color.white.opacity(0.22), lineWidth: 2.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
