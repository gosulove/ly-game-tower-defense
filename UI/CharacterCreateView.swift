import SwiftUI

/// 首次啟動創角與命名畫面（高清古風城樓背景 + 真實透明 PNG 男/女將軍立繪，上方城樓完整露出不遮擋）
struct CharacterCreateView: View {
    @ObservedObject var profileStore: PlayerProfileStore
    let onComplete: () -> Void

    @State private var commanderName: String = ""
    @State private var selectedGender: GeneralGender = .male
    @FocusState private var isNameFocused: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 高清古風手繪城樓與竹林遠景背景（移除舊幾何方塊）
                Image("bg_char_create")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 上方城樓完整露出保留區，不放任何遮擋標題
                    Spacer()
                        .frame(height: max(180, geo.size.height * 0.28))

                    // 主公名號輸入框 + 右側毛筆隨機命名按鈕
                    nameInputBar
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)

                    // 男將軍 / 女將軍 高清透明立繪 + 木台選擇區
                    HStack(spacing: 14) {
                        generalSelectionCard(.male, maxCardHeight: min(285, geo.size.height * 0.36))
                        generalSelectionCard(.female, maxCardHeight: min(285, geo.size.height * 0.36))
                    }
                    .padding(.horizontal, 18)

                    Spacer(minLength: 14)

                    // 底部「開啟征程」主按鈕
                    Button {
                        isNameFocused = false
                        profileStore.createProfile(name: commanderName, gender: selectedGender)
                        onComplete()
                    } label: {
                        Text("開啟征程")
                            .tracking(2)
                            .frame(minWidth: 220)
                    }
                    .buttonStyle(OrnatePrimaryButtonStyle())
                    .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 14))
                }
            }
            .onTapGesture {
                isNameFocused = false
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
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AncientTheme.parchmentMid.opacity(0.68))
            )

            // 右側毛筆隨機命名按鈕
            Button {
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

    // MARK: - General Pedestal Card

    private func generalSelectionCard(_ gender: GeneralGender, maxCardHeight: CGFloat) -> some View {
        let isSelected = selectedGender == gender

        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                selectedGender = gender
            }
        } label: {
            VStack(spacing: 8) {
                // 特性標籤（攻守兼備 / 迅捷破敵）
                HStack(spacing: 5) {
                    Image(systemName: gender == .male ? "shield.fill" : "bolt.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AncientTheme.goldBright)
                    Text(gender.traitBadge)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AncientTheme.parchmentLight)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(AncientTheme.woodMedium)
                        .overlay(Capsule().stroke(AncientTheme.goldBright.opacity(0.8), lineWidth: 1.5))
                )

                // 高清手繪透明立繪 + 發光木質底座
                ZStack(alignment: .bottom) {
                    // 木質底座與選中光暈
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
                                .fill(isSelected ? AncientTheme.goldBright.opacity(0.75) : Color.white.opacity(0.20))
                                .frame(height: 18)
                                .padding(.horizontal, 14)
                                .offset(y: -4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isSelected ? AncientTheme.goldBright : AncientTheme.woodDark, lineWidth: 2.5)
                        )

                    if isSelected {
                        Ellipse()
                            .fill(
                                RadialGradient(
                                    colors: [AncientTheme.goldBright.opacity(0.55), .clear],
                                    center: .center,
                                    startRadius: 8,
                                    endRadius: 82
                                )
                            )
                            .frame(height: 150)
                            .offset(y: -20)
                    }

                    Image(gender.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: max(150, maxCardHeight - 76))
                        .shadow(color: isSelected ? AncientTheme.goldBright.opacity(0.55) : AncientTheme.inkBrown.opacity(0.35), radius: isSelected ? 10 : 4, x: 0, y: 4)
                        .padding(.bottom, 16)
                }
                .frame(height: max(180, maxCardHeight - 54))

                // 名牌（男將軍 / 女將軍）
                Text(gender.title)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(isSelected ? AncientTheme.vermilionDeep : AncientTheme.inkBrown)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 7)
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
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isSelected ? AncientTheme.goldBright.opacity(0.20) : Color.black.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(isSelected ? AncientTheme.goldBright : Color.clear, lineWidth: 2.5)
                    )
            )
            .scaleEffect(isSelected ? 1.03 : 0.96)
        }
        .buttonStyle(.plain)
    }
}
