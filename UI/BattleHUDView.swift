import SwiftUI

/// 第一關動態安全區 HUD（頂部狀態列、木牌、暫停/2X、左下角主動技能）
struct BattleHUDView: View {
    @ObservedObject var viewModel: BattleViewModel
    let onPauseTap: () -> Void
    let onSpeedTap: () -> Void
    let onSkillTap: (ActiveSkillType) -> Void
    let onCancelTargeting: () -> Void
    let onCallNextWaveEarly: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // 頂部 HUD（自動錨定於 top - safeArea）
            topHUD
                .padding(.horizontal, 12)
                .padding(.top, 6)

            // 短暫戰鬥橫幅提示
            if let banner = viewModel.transientBanner {
                Text(banner)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(AncientTheme.parchmentLight)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(AncientTheme.woodDark.opacity(0.90))
                            .overlay(Capsule().stroke(AncientTheme.goldBright, lineWidth: 2))
                    )
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // 技能瞄準提示條
            if let targeting = viewModel.targetingSkill {
                HStack(spacing: 10) {
                    Image(systemName: "scope")
                        .foregroundColor(AncientTheme.goldBright)
                    Text("點擊道路施放「\(targeting.displayName)」（再點圖示自動鎖定）")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Button("取消") {
                        onCancelTargeting()
                    }
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(AncientTheme.inkBrown)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(AncientTheme.goldBright))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(AncientTheme.vermilionDeep.opacity(0.92))
                        .overlay(Capsule().stroke(AncientTheme.goldBright, lineWidth: 2))
                )
                .padding(.top, 8)
            }

            Spacer()

            // 左下角主動技能列（自動錨定於 bottom - safeArea）
            HStack(alignment: .bottom) {
                bottomLeftSkillsDock
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.transientBanner)
        .animation(.easeInOut(duration: 0.2), value: viewModel.targetingSkill)
    }

    // MARK: - Top HUD

    private var topHUD: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                // 紅心 20 + 銅錢 200 + 紅色戰旗 1/10（不寫「波次」二字）
                HStack(spacing: 0) {
                    HStack(spacing: 12) {
                        HStack(spacing: 5) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red: 0.94, green: 0.24, blue: 0.20))
                            Text("\(viewModel.lives)")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .monospacedDigit()
                        }

                        HStack(spacing: 5) {
                            ZStack {
                                Circle()
                                    .fill(AncientTheme.goldBright)
                                    .frame(width: 20, height: 20)
                                    .overlay(Circle().stroke(AncientTheme.goldDeep, lineWidth: 1.5))
                                RoundedRectangle(cornerRadius: 1)
                                    .stroke(AncientTheme.woodDark, lineWidth: 1.4)
                                    .frame(width: 7, height: 7)
                            }
                            Text("\(viewModel.gold)")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.goldBright)
                                .monospacedDigit()
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AncientTheme.woodMedium)
                    )

                    // 右半：紅色戰旗小圖示 + 1/10
                    HStack(spacing: 5) {
                        RedWarBannerIcon()
                        Text("\(viewModel.currentWave)/\(viewModel.totalWaves)")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(AncientTheme.inkBrown)
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AncientTheme.parchmentLight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(AncientTheme.goldDeep, lineWidth: 3)
                        )
                        .shadow(color: AncientTheme.inkBrown.opacity(0.35), radius: 4, x: 0, y: 2)
                )

                // 左上角木牌：第一關：竹林關口 + 提前出兵按鈕
                HStack(spacing: 8) {
                    Text(Level1Config.levelTitle)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(AncientTheme.inkBrown)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(AncientTheme.parchmentLight)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(AncientTheme.woodMedium, lineWidth: 2.5)
                                )
                                .shadow(color: AncientTheme.inkBrown.opacity(0.25), radius: 2, x: 0, y: 1.5)
                        )

                    if viewModel.canCallNextWaveEarly, let countdown = viewModel.nextWaveCountdown {
                        Button(action: onCallNextWaveEarly) {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 11))
                                Text("提前出兵 \(countdown)s")
                                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                                    .monospacedDigit()
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(AncientTheme.vermilion)
                                    .overlay(Capsule().stroke(AncientTheme.goldBright, lineWidth: 1.8))
                            )
                        }
                    }
                }
            }

            Spacer(minLength: 4)

            // 右上角：暫停鍵 + 2X 加速鍵
            VStack(spacing: 8) {
                Button(action: onPauseTap) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AncientTheme.woodLight, AncientTheme.woodMedium],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(Circle().strokeBorder(AncientTheme.goldBright, lineWidth: 2.5))
                            .shadow(color: AncientTheme.inkBrown.opacity(0.35), radius: 3, x: 0, y: 2)
                        Image(systemName: "pause.fill")
                            .font(.system(size: 17, weight: .black))
                            .foregroundColor(AncientTheme.parchmentLight)
                    }
                    .frame(width: 44, height: 44)
                }
                .accessibilityLabel("暫停遊戲")

                Button(action: onSpeedTap) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: viewModel.speedMultiplier == 2
                                        ? [Color(red: 0.96, green: 0.45, blue: 0.16), AncientTheme.vermilion]
                                        : [AncientTheme.woodLight, AncientTheme.woodMedium],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(Circle().strokeBorder(AncientTheme.goldBright, lineWidth: 2.5))
                            .shadow(color: AncientTheme.inkBrown.opacity(0.35), radius: 3, x: 0, y: 2)
                        Text("2X")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(viewModel.speedMultiplier == 2 ? .white : AncientTheme.parchmentLight)
                    }
                    .frame(width: 44, height: 44)
                    .shadow(color: viewModel.speedMultiplier == 2 ? AncientTheme.goldBright.opacity(0.8) : .clear, radius: 6)
                }
                .accessibilityLabel(viewModel.speedMultiplier == 2 ? "切換回正常速度" : "開啟二倍速")
            }
        }
    }

    // MARK: - Bottom-Left Active Skills

    private var bottomLeftSkillsDock: some View {
        HStack(spacing: 12) {
            skillButton(.rollingBoulder)
            skillButton(.summonReinforcements)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AncientTheme.woodMedium.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(AncientTheme.goldBright, lineWidth: 2.5)
                )
                .shadow(color: AncientTheme.inkBrown.opacity(0.4), radius: 5, x: 0, y: 3)
        )
    }

    private func skillButton(_ skill: ActiveSkillType) -> some View {
        let remaining = viewModel.cooldownRemaining(for: skill)
        let isReady = remaining <= 0.05
        let isTargeting = viewModel.targetingSkill == skill

        return Button {
            onSkillTap(skill)
        } label: {
            VStack(spacing: 3) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: skill == .rollingBoulder
                                    ? [Color(red: 1.0, green: 0.52, blue: 0.15), Color(red: 0.56, green: 0.18, blue: 0.08)]
                                    : [Color(red: 0.96, green: 0.78, blue: 0.28), AncientTheme.woodMedium],
                                center: .center,
                                startRadius: 4,
                                endRadius: 30
                            )
                        )
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    isTargeting ? Color.white : (isReady ? AncientTheme.goldBright : Color.gray),
                                    lineWidth: isTargeting ? 3.5 : 2.8
                                )
                        )

                    Image(systemName: skill == .rollingBoulder ? "flame.circle.fill" : "shield.lefthalf.filled")
                        .font(.system(size: 27, weight: .bold))
                        .foregroundColor(skill == .rollingBoulder ? Color(red: 1.0, green: 0.92, blue: 0.65) : AncientTheme.parchmentLight)

                    if !isReady {
                        Circle()
                            .fill(Color.black.opacity(0.62))
                        Text("\(Int(ceil(remaining)))s")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .monospacedDigit()
                    }
                }
                .frame(width: 58, height: 58)
                .shadow(color: isTargeting ? AncientTheme.goldBright : .clear, radius: 8)

                Text(skill.displayName)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(AncientTheme.parchmentLight)
            }
        }
        .disabled(!isReady)
        .buttonStyle(.plain)
    }
}
