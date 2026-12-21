import SwiftUI
import SpriteKit

/// SpriteKit SKView 容器（滿屏 ignoresSafeArea + aspectFill，完美適配 iPhone 與 iPad 豎屏）
private struct SpriteKitContainerView: UIViewRepresentable {
    let scene: Level1Scene

    func makeUIView(context: Context) -> SKView {
        let view = SKView(frame: .zero)
        view.ignoresSiblingOrder = true
        view.showsFPS = false
        view.showsNodeCount = false
        view.backgroundColor = UIColor(red: 0.64, green: 0.77, blue: 0.45, alpha: 1)
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        if uiView.scene !== scene {
            uiView.presentScene(scene)
        }
    }
}

/// 第一關《竹林關口》完整戰鬥主畫面（整合 SpriteKit 場景、安全區 HUD、建塔選單、角色演出與結算）
struct Level1BattleView: View {
    let playerProfile: PlayerProfile
    let onRecordVictory: (Int) -> Void
    let onSwitchGeneral: () -> Void
    let onReturnToMap: () -> Void

    @StateObject private var viewModel = BattleViewModel()
    @State private var scene: Level1Scene?

    var body: some View {
        ZStack {
            // 1. 底層 SpriteKit 戰鬥場景（滿屏無黑邊）
            if let activeScene = scene {
                SpriteKitContainerView(scene: activeScene)
                    .ignoresSafeArea()
            } else {
                Color(red: 0.64, green: 0.77, blue: 0.45)
                    .ignoresSafeArea()
            }

            // 2. 動態安全區 HUD（頂部狀態列、木牌、暫停/2X、左下角主動技能）
            BattleHUDView(
                viewModel: viewModel,
                onPauseTap: { scene?.setPaused(true) },
                onSpeedTap: { scene?.toggleSpeed() },
                onSkillTap: { skill in scene?.handleSkillButtonTap(skill) },
                onCancelTargeting: { scene?.cancelTargetingSkill() },
                onCallNextWaveEarly: { scene?.callNextWaveEarly() }
            )

            // 3. 角色演出層（主公氣泡位於技能列上方 + 諸葛亮右上緊湊提示，支援點擊關閉）
            CharacterCueOverlayView(
                generalGender: playerProfile.gender,
                generalCue: viewModel.generalCue,
                strategistCue: viewModel.strategistCue,
                onDismissStrategist: { viewModel.dismissStrategistCue() },
                onDismissGeneral: { viewModel.dismissGeneralCue() }
            )

            // 4. 造塔位建造 / 升級 / 出售面板
            if let selectedPad = viewModel.selectedPad, viewModel.phase == .playing {
                TowerActionOverlayView(
                    selectedPad: selectedPad,
                    currentGold: viewModel.gold,
                    onBuild: { towerType in
                        scene?.buildTower(towerType, onPad: selectedPad.padID)
                    },
                    onUpgrade: {
                        scene?.upgradeTower(onPad: selectedPad.padID)
                    },
                    onSell: {
                        scene?.sellTower(onPad: selectedPad.padID)
                    },
                    onDismiss: {
                        scene?.clearSelection()
                    }
                )
            }

            // 5. 暫停彈窗
            if viewModel.phase == .paused {
                PauseModalView(
                    onResume: { scene?.setPaused(false) },
                    onRestart: { scene?.restartLevel() },
                    onSwitchGeneral: {
                        scene?.setPaused(true)
                        onSwitchGeneral()
                    },
                    onReturnToMap: {
                        scene?.setPaused(true)
                        onReturnToMap()
                    }
                )
            }

            // 6. 結算畫面（勝利 1～3 星 / 失敗）
            if case .victory(let stars) = viewModel.phase {
                ResultModalView(
                    isVictory: true,
                    stars: stars,
                    currentWave: viewModel.currentWave,
                    totalWaves: viewModel.totalWaves,
                    defeatedCount: viewModel.defeatedCount,
                    remainingLives: viewModel.lives,
                    maxLives: viewModel.maxLives,
                    onRetry: { scene?.restartLevel() },
                    onReturnToMap: onReturnToMap
                )
            } else if viewModel.phase == .defeat {
                ResultModalView(
                    isVictory: false,
                    stars: 0,
                    currentWave: viewModel.currentWave,
                    totalWaves: viewModel.totalWaves,
                    defeatedCount: viewModel.defeatedCount,
                    remainingLives: 0,
                    maxLives: viewModel.maxLives,
                    onRetry: { scene?.restartLevel() },
                    onReturnToMap: onReturnToMap
                )
            }
        }
        .onAppear {
            if scene == nil {
                scene = Level1Scene(
                    viewModel: viewModel,
                    playerProfile: playerProfile,
                    onVictory: onRecordVictory
                )
            }
        }
    }
}
