import SwiftUI

/// 角色極簡演出層：
/// 1. 男/女將軍（主公）：不上戰場走位，僅於角落負責開戰打氣、漏怪焦急表情與過關歡呼
/// 2. 諸葛亮（軍師，方案 A）：關鍵波次彈出戰術提示氣泡，施放主動技能時頭像閃現揮扇
struct CharacterCueOverlayView: View {
    let generalGender: GeneralGender
    let generalCue: CharacterCue?
    let strategistCue: CharacterCue?

    var body: some View {
        VStack {
            // 諸葛亮（軍師）關鍵波次氣泡 / 釋放技能揮扇閃現
            if let strategist = strategistCue {
                HStack(alignment: .center, spacing: 10) {
                    ZhugeLiangAvatarView(isWavingFan: strategist.isFanWave, size: strategist.isFanWave ? 64 : 54)
                        .shadow(color: strategist.isFanWave ? AncientTheme.goldBright : .black.opacity(0.25), radius: strategist.isFanWave ? 10 : 4)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text("軍師・\(strategist.title)")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(AncientTheme.jadeGreen)
                            if strategist.isFanWave {
                                Text("妙計施放")
                                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(AncientTheme.vermilion))
                            }
                        }

                        Text(strategist.message)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AncientTheme.inkBrown)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AncientTheme.parchmentLight.opacity(0.96))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(
                                    strategist.isFanWave ? AncientTheme.goldBright : AncientTheme.jadeGreen,
                                    lineWidth: strategist.isFanWave ? 3 : 2
                                )
                        )
                        .shadow(color: AncientTheme.inkBrown.opacity(0.32), radius: 6, x: 0, y: 3)
                )
                .padding(.horizontal, 14)
                .padding(.top, 118)
                .transition(.scale(scale: 0.92).combined(with: .opacity))
            }

            Spacer()

            // 主公（男/女將軍）右下角氣氛互動氣泡
            if let general = generalCue {
                HStack(alignment: .bottom) {
                    Spacer()
                    HStack(alignment: .center, spacing: 8) {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("主公・\(general.title)")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(general.mood == .anxious ? AncientTheme.vermilion : AncientTheme.woodMedium)
                            Text(general.message)
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(AncientTheme.inkBrown)
                                .multilineTextAlignment(.trailing)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        GeneralAvatarView(gender: generalGender, mood: general.mood, size: 54)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AncientTheme.parchmentLight.opacity(0.95))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(
                                        general.mood == .anxious ? AncientTheme.vermilion : AncientTheme.goldDeep,
                                        lineWidth: 2.2
                                    )
                            )
                            .shadow(color: AncientTheme.inkBrown.opacity(0.3), radius: 5, x: 0, y: 2)
                    )
                    .frame(maxWidth: 265, alignment: .trailing)
                }
                .padding(.trailing, 12)
                .padding(.bottom, 16)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .allowsHitTesting(false)
        .animation(.spring(response: 0.30, dampingFraction: 0.78), value: strategistCue?.id)
        .animation(.spring(response: 0.30, dampingFraction: 0.78), value: generalCue?.id)
    }
}
