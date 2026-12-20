import SwiftUI

/// 戰鬥暫停彈窗
struct PauseModalView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onReturnToMap: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.52)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("戰局暫停")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundColor(AncientTheme.inkBrown)

                Text(Level1Config.levelTitle)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AncientTheme.woodMedium)

                VStack(spacing: 12) {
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

                    Button(action: onReturnToMap) {
                        Text("返回地圖")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OrnateWoodButtonStyle())
                }
                .padding(.top, 4)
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
