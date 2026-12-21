import SwiftUI

/// 角色極簡演出層（精簡尺寸、防遮擋排版、2.5 秒自動淡出且支援點擊立即關閉）：
/// 1. 諸葛亮（軍師，方案 A）：右上天空區緊湊呈現，絕不遮擋左上竹林關口、波次橫幅與「提前出兵」按鈕
/// 2. 男/女將軍（主公）：固定於底部技能列上方並靠右對齊，絕不壓到「滾石術」與「召喚援軍」
struct CharacterCueOverlayView: View {
    let generalGender: GeneralGender
    let generalCue: CharacterCue?
    let strategistCue: CharacterCue?
    let onDismissStrategist: () -> Void
    let onDismissGeneral: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // 諸葛亮（軍師）緊湊氣泡：靠右置於暫停/2X與波次橫幅下方，避開左上出兵口與提前出兵鍵
            if let strategist = strategistCue {
                HStack {
                    Spacer(minLength: 0)
                    HStack(alignment: .center, spacing: 7) {
                        ZhugeLiangAvatarView(
                            isWavingFan: strategist.isFanWave,
                            size: strategist.isFanWave ? 48 : 40
                        )
                        .shadow(
                            color: strategist.isFanWave ? AncientTheme.goldBright : .black.opacity(0.22),
                            radius: strategist.isFanWave ? 7 : 3
                        )

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Text("軍師・\(strategist.title)")
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundColor(AncientTheme.jadeGreen)
                                if strategist.isFanWave {
                                    Text("妙計")
                                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1)
                                        .background(Capsule().fill(AncientTheme.vermilion))
                                }
                                Spacer(minLength: 2)
                                Image(systemName: "xmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(AncientTheme.woodMedium.opacity(0.7))
                            }

                            Text(strategist.message)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .frame(maxWidth: 232, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(AncientTheme.parchmentLight.opacity(0.95))
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(
                                        strategist.isFanWave ? AncientTheme.goldBright : AncientTheme.jadeGreen,
                                        lineWidth: strategist.isFanWave ? 2.5 : 1.8
                                    )
                            )
                            .shadow(color: AncientTheme.inkBrown.opacity(0.28), radius: 5, x: 0, y: 2)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onDismissStrategist()
                    }
                }
                .padding(.trailing, 12)
                .padding(.top, 146)
                .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .topTrailing)))
            }

            Spacer(minLength: 0)

            // 主公（男/女將軍）氣泡：上移至底部技能列上方並靠右對齊，絕對不遮擋滾石術與召喚援軍
            if let general = generalCue {
                HStack {
                    Spacer(minLength: 0)
                    HStack(alignment: .center, spacing: 7) {
                        VStack(alignment: .trailing, spacing: 2) {
                            HStack(spacing: 4) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(AncientTheme.woodMedium.opacity(0.7))
                                Text("主公・\(general.title)")
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundColor(general.mood == .anxious ? AncientTheme.vermilion : AncientTheme.woodMedium)
                            }
                            Text(general.message)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                                .multilineTextAlignment(.trailing)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        GeneralAvatarView(gender: generalGender, mood: general.mood, size: 42)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(maxWidth: 235, alignment: .trailing)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(AncientTheme.parchmentLight.opacity(0.95))
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(
                                        general.mood == .anxious ? AncientTheme.vermilion : AncientTheme.goldDeep,
                                        lineWidth: 2.0
                                    )
                            )
                            .shadow(color: AncientTheme.inkBrown.opacity(0.28), radius: 5, x: 0, y: 2)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onDismissGeneral()
                    }
                }
                .padding(.trailing, 12)
                .padding(.bottom, 110)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.22), value: strategistCue?.id)
        .animation(.easeInOut(duration: 0.22), value: generalCue?.id)
    }
}
