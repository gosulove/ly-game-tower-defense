import SwiftUI

/// 戰鬥暫停彈窗（含音效開關；BGM 介面已於 SoundManager 預留）
struct PauseModalView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onSwitchGeneral: () -> Void
    let onReturnToMap: () -> Void

    @State private var sfxEnabled: Bool = SoundManager.shared.isSFXEnabled

    var body: some View {
        ZStack {
            Color.black.opacity(0.52)
                .ignoresSafeArea()

            VStack(spacing: 15) {
                Text("戰局暫停")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundColor(AncientTheme.inkBrown)

                Text(Level1Config.levelTitle)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AncientTheme.woodMedium)

                // 戰鬥音效開關
                Button {
                    sfxEnabled.toggle()
                    SoundManager.shared.setSFXEnabled(sfxEnabled)
                    if sfxEnabled {
                        SoundManager.shared.play(.towerBuild)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: sfxEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .foregroundColor(sfxEnabled ? AncientTheme.jadeGreen : AncientTheme.vermilion)
                        Text(sfxEnabled ? "戰鬥音效：開啟" : "戰鬥音效：關閉")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(AncientTheme.inkBrown)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AncientTheme.parchmentMid.opacity(0.75))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(AncientTheme.woodLight, lineWidth: 1.5)
                            )
                    )
                }
                .buttonStyle(.plain)

                VStack(spacing: 11) {
                    Button(action: onResume) {
                        Text("繼續戰鬥")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrnatePrimaryButtonStyle())

                    Button(action: onRestart) {
                        Text("重新挑戰")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrnateWoodButtonStyle())

                    Button(action: onSwitchGeneral) {
                        Text("切換主公 / 重新創角")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrnateWoodButtonStyle())

                    Button(action: onReturnToMap) {
                        Text("返回地圖")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrnateWoodButtonStyle())
                }
                .padding(.top, 2)
            }
            .padding(24)
            .frame(maxWidth: 310)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AncientTheme.parchmentLight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(AncientTheme.goldDeep, lineWidth: 3.5)
                    )
                    .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 6)
            )
            .padding(.horizontal, 28)
        }
    }
}
