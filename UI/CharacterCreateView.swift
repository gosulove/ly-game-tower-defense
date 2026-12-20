import SwiftUI

/// 首次啟動創角與命名畫面（對齊 01_character_create.jpg：上方城樓完整露出不遮擋）
struct CharacterCreateView: View {
    @ObservedObject var profileStore: PlayerProfileStore
    let onComplete: () -> Void

    @State private var commanderName: String = ""
    @State private var selectedGender: GeneralGender = .male
    @FocusState private var isNameFocused: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 全屏古風山水與城樓背景（上方預留城樓完整露出空間）
                ancientPavilionBackground(size: geo.size)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 上方城樓完整保留區，絕不放遮擋標題或橫幅
                    Spacer()
                        .frame(height: max(185, geo.size.height * 0.27))

                    // 主公名號輸入框 + 右側毛筆隨機命名按鈕
                    nameInputBar
                        .padding(.horizontal, 26)
                        .padding(.bottom, 18)

                    // 男將軍 / 女將軍 雙角色木台選擇區
                    HStack(spacing: 18) {
                        generalSelectionCard(.male)
                        generalSelectionCard(.female)
                    }
                    .padding(.horizontal, 22)

                    Spacer(minLength: 16)

                    // 底部「開啟征程」主按鈕
                    Button {
                        isNameFocused = false
                        profileStore.createProfile(name: commanderName, gender: selectedGender)
                        onComplete()
                    } label: {
                        HStack(spacing: 10) {
                            Text("開啟征程")
                                .tracking(2)
                        }
                        .frame(minWidth: 210)
                    }
                    .buttonStyle(OrnatePrimaryButtonStyle())
                    .padding(.bottom, max(26, geo.safeAreaInsets.bottom + 14))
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
                    .fill(AncientTheme.parchmentMid.opacity(0.65))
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
                .fill(AncientTheme.parchmentLight)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(AncientTheme.woodMedium, lineWidth: 3)
                )
                .shadow(color: AncientTheme.inkBrown.opacity(0.25), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - General Pedestal Card

    private func generalSelectionCard(_ gender: GeneralGender) -> some View {
        let isSelected = selectedGender == gender

        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                selectedGender = gender
            }
        } label: {
            VStack(spacing: 10) {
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
                        .overlay(Capsule().stroke(AncientTheme.goldBright.opacity(0.75), lineWidth: 1.5))
                )

                // 角色展示與發光木質底座
                ZStack(alignment: .bottom) {
                    // 木質底座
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
                                .fill(isSelected ? AncientTheme.goldBright.opacity(0.65) : Color.white.opacity(0.18))
                                .frame(height: 18)
                                .padding(.horizontal, 14)
                                .offset(y: -4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isSelected ? AncientTheme.goldBright : AncientTheme.woodDark, lineWidth: 2.5)
                        )

                    // Q 版將軍立繪頭像
                    VStack(spacing: 2) {
                        GeneralAvatarView(gender: gender, mood: isSelected ? .victory : .cheer, size: 96)
                            .shadow(color: isSelected ? AncientTheme.goldBright.opacity(0.65) : .clear, radius: 10)

                        // 盔甲衣擺簡繪
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(gender == .male
                                  ? Color(red: 0.45, green: 0.52, blue: 0.60)
                                  : AncientTheme.vermilion)
                            .frame(width: 64, height: 42)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AncientTheme.goldBright, lineWidth: 2)
                            )
                            .offset(y: -12)
                    }
                    .padding(.bottom, 16)
                }
                .frame(height: 168)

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
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isSelected ? AncientTheme.goldBright.opacity(0.18) : Color.black.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(isSelected ? AncientTheme.goldBright : Color.clear, lineWidth: 2.5)
                    )
            )
            .scaleEffect(isSelected ? 1.03 : 0.96)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Ancient Pavilion Scenic Background

    private func ancientPavilionBackground(size: CGSize) -> some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [
                    Color(red: 0.78, green: 0.90, blue: 0.87),
                    Color(red: 0.94, green: 0.92, blue: 0.80),
                    Color(red: 0.78, green: 0.84, blue: 0.56)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // 遠山與白雲
            Ellipse()
                .fill(Color(red: 0.58, green: 0.75, blue: 0.58).opacity(0.65))
                .frame(width: size.width * 0.9, height: 190)
                .offset(x: -size.width * 0.28, y: 120)
            Ellipse()
                .fill(Color(red: 0.54, green: 0.72, blue: 0.52).opacity(0.7))
                .frame(width: size.width * 0.9, height: 200)
                .offset(x: size.width * 0.30, y: 115)

            // 上方完整露出的古風雙層城樓
            VStack(spacing: 0) {
                // 上簷
                pavilionRoof(width: 156, height: 34)
                // 上閣
                Rectangle()
                    .fill(Color(red: 0.72, green: 0.28, blue: 0.20))
                    .frame(width: 102, height: 22)
                    .overlay(Rectangle().stroke(AncientTheme.woodDark, lineWidth: 2))
                // 下簷
                pavilionRoof(width: 210, height: 34)
                // 城樓正殿與城門
                ZStack(alignment: .bottom) {
                    Rectangle()
                        .fill(Color(red: 0.76, green: 0.36, blue: 0.26))
                        .frame(width: 156, height: 52)
                        .overlay(Rectangle().stroke(AncientTheme.woodDark, lineWidth: 2))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AncientTheme.woodDark)
                        .frame(width: 44, height: 36)
                }
                // 橫貫白石城牆
                Rectangle()
                    .fill(Color(red: 0.84, green: 0.80, blue: 0.72))
                    .frame(width: size.width + 40, height: 26)
                    .overlay(Rectangle().stroke(AncientTheme.woodMedium, lineWidth: 2))
            }
            .padding(.top, 56)

            // 中央暖黃土道（貫通至底部）
            RoundedRectangle(cornerRadius: 48)
                .fill(Color(red: 0.92, green: 0.85, blue: 0.68).opacity(0.82))
                .frame(width: min(size.width * 0.66, 360), height: size.height * 0.72)
                .offset(y: size.height * 0.30)
        }
    }

    private func pavilionRoof(width: CGFloat, height: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: height))
            path.addQuadCurve(to: CGPoint(x: width * 0.25, y: 0), control: CGPoint(x: width * 0.12, y: height * 0.55))
            path.addLine(to: CGPoint(x: width * 0.75, y: 0))
            path.addQuadCurve(to: CGPoint(x: width, y: height), control: CGPoint(x: width * 0.88, y: height * 0.55))
            path.closeSubpath()
        }
        .fill(Color(red: 0.32, green: 0.42, blue: 0.46))
        .overlay(
            Path { path in
                path.move(to: CGPoint(x: 0, y: height))
                path.addQuadCurve(to: CGPoint(x: width * 0.25, y: 0), control: CGPoint(x: width * 0.12, y: height * 0.55))
                path.addLine(to: CGPoint(x: width * 0.75, y: 0))
                path.addQuadCurve(to: CGPoint(x: width, y: height), control: CGPoint(x: width * 0.88, y: height * 0.55))
                path.closeSubpath()
            }
            .stroke(AncientTheme.goldBright, lineWidth: 2)
        )
        .frame(width: width, height: height)
    }
}
