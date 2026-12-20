import SwiftUI

/// 造塔位互動面板（空位顯示 4 種防禦塔建造選單；已有塔位顯示升級與出售選單）
struct TowerActionOverlayView: View {
    let selectedPad: SelectedPadInfo
    let currentGold: Int
    let onBuild: (TowerType) -> Void
    let onUpgrade: () -> Void
    let onSell: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 10) {
                HStack {
                    if selectedPad.isEmpty {
                        Text("選擇防禦塔建造")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(AncientTheme.inkBrown)
                    } else if let stats = selectedPad.currentStats {
                        HStack(spacing: 6) {
                            Text(stats.displayName)
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                            Text(String(repeating: "★", count: selectedPad.towerLevel))
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(AncientTheme.goldDeep)
                        }
                    }

                    Spacer()

                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AncientTheme.woodMedium)
                    }
                }

                if selectedPad.isEmpty {
                    buildTowerGrid
                } else {
                    manageTowerBar
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AncientTheme.parchmentLight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(AncientTheme.goldDeep, lineWidth: 3)
                    )
                    .shadow(color: AncientTheme.inkBrown.opacity(0.4), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 14)
            .padding(.bottom, 108)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var buildTowerGrid: some View {
        HStack(spacing: 8) {
            ForEach(TowerType.allCases) { type in
                let affordable = currentGold >= type.buildCost
                Button {
                    onBuild(type)
                } label: {
                    VStack(spacing: 5) {
                        ZStack {
                            Circle()
                                .fill(towerAccentColor(type).opacity(affordable ? 0.22 : 0.08))
                                .frame(width: 44, height: 44)
                            Image(systemName: towerSymbol(type))
                                .font(.system(size: 21, weight: .bold))
                                .foregroundColor(affordable ? towerAccentColor(type) : .gray)
                        }

                        Text(type.baseName)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(affordable ? AncientTheme.inkBrown : .gray)
                            .lineLimit(1)

                        Text(type.roleDescription)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundColor(AncientTheme.woodMedium)
                            .lineLimit(1)

                        HStack(spacing: 3) {
                            Image(systemName: "dollarsign.circle.fill")
                                .font(.system(size: 11))
                            Text("\(type.buildCost)")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                        }
                        .foregroundColor(affordable ? AncientTheme.goldDeep : AncientTheme.vermilion)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(affordable ? AncientTheme.parchmentMid.opacity(0.65) : Color.gray.opacity(0.14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(affordable ? AncientTheme.woodLight : Color.gray.opacity(0.4), lineWidth: 1.5)
                            )
                    )
                }
                .disabled(!affordable)
                .buttonStyle(.plain)
            }
        }
    }

    private var manageTowerBar: some View {
        HStack(spacing: 12) {
            if let nextStats = selectedPad.nextLevelStats,
               let cost = selectedPad.currentStats?.upgradeCost {
                let affordable = currentGold >= cost
                Button(action: onUpgrade) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("升級：\(nextStats.displayName)")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                            Text("花費 \(cost) 銅錢")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                        }
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(affordable ? AncientTheme.jadeGreen : Color.gray)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AncientTheme.goldBright, lineWidth: 2)
                            )
                    )
                }
                .disabled(!affordable)
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "crown.fill")
                        .foregroundColor(AncientTheme.goldDeep)
                    Text("已達最高階")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(AncientTheme.inkBrown)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AncientTheme.parchmentMid)
                )
            }

            // 出售按鈕
            Button(action: onSell) {
                VStack(spacing: 2) {
                    Text("出售")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                    Text("+\(selectedPad.sellRefund)")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                }
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AncientTheme.vermilion)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(AncientTheme.goldBright.opacity(0.9), lineWidth: 2)
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func towerSymbol(_ type: TowerType) -> String {
        switch type {
        case .arrow: return "arrow.up.right.circle.fill"
        case .catapult: return "burst.fill"
        case .frost: return "snowflake"
        case .barracks: return "shield.fill"
        }
    }

    private func towerAccentColor(_ type: TowerType) -> Color {
        switch type {
        case .arrow: return Color(red: 0.72, green: 0.36, blue: 0.14)
        case .catapult: return AncientTheme.vermilion
        case .frost: return Color(red: 0.18, green: 0.56, blue: 0.80)
        case .barracks: return AncientTheme.jadeGreen
        }
    }
}
