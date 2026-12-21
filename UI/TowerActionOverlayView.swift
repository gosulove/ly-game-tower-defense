import SwiftUI

/// 造塔位互動面板（使用真實高清透明防禦塔 PNG：箭塔、投石塔、寒冰塔、兵營與諸葛連弩升級預覽）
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
                    .fill(AncientTheme.parchmentLight.opacity(0.97))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(AncientTheme.goldDeep, lineWidth: 3)
                    )
                    .shadow(color: AncientTheme.inkBrown.opacity(0.4), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 14)
            .padding(.bottom, 112)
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
                    VStack(spacing: 4) {
                        Image(type.assetName(for: 1))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 56, height: 56)
                            .opacity(affordable ? 1.0 : 0.45)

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
                            .fill(affordable ? AncientTheme.parchmentMid.opacity(0.68) : Color.gray.opacity(0.14))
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
            if let towerType = selectedPad.towerType,
               let nextStats = selectedPad.nextLevelStats,
               let cost = selectedPad.currentStats?.upgradeCost {
                let affordable = currentGold >= cost
                Button(action: onUpgrade) {
                    HStack(spacing: 8) {
                        Image(towerType.assetName(for: selectedPad.towerLevel + 1))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(Color.white.opacity(0.22)))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("升級：\(nextStats.displayName)")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                            Text("花費 \(cost) 銅錢")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                        }
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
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
                HStack(spacing: 8) {
                    if let towerType = selectedPad.towerType {
                        Image(towerType.assetName(for: selectedPad.towerLevel))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 38, height: 38)
                    }
                    Text("已達最高階")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(AncientTheme.inkBrown)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AncientTheme.parchmentMid)
                )
            }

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
                .padding(.vertical, 10)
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
}
