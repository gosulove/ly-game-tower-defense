import SpriteKit
import UIKit

/// 第一關《竹林關口》核心 SpriteKit 戰鬥場景
final class Level1Scene: SKScene {
    private weak var viewModel: BattleViewModel?
    private let playerProfile: PlayerProfile
    private let onVictory: (Int) -> Void

    // 世界根節點（便於統一管理倍速、暫停與震動）
    private let worldNode = SKNode()
    private let effectsLayer = SKNode()
    private var mapNode: Level1MapNode?
    private var targetingHintNode: SKShapeNode?

    // 場上實體集合
    private var towerPads: [TowerPadNode] = []
    private var enemies: [EnemyNode] = []
    private var soldiers: [SoldierNode] = []
    private var projectiles: [ProjectileNode] = []

    // 戰鬥運行狀態
    private var lives: Int = Level1Config.initialLives
    private var gold: Int = Level1Config.initialGold
    private var defeatedCount: Int = 0
    private var speedMultiplier: Int = 1
    private var isBattlePaused: Bool = false
    private var isBattleEnded: Bool = false

    // 主動技能冷卻與瞄準狀態
    private var rollingBoulderCooldown: TimeInterval = 0
    private var reinforcementsCooldown: TimeInterval = 0
    private var activeTargetingSkill: ActiveSkillType?

    // 波次排程狀態
    private var currentWaveIndex: Int = -1 // 0-based (0...9)
    private var activeSpawners: [PendingSpawnEvent] = []
    private var waveElapsed: TimeInterval = 0
    private var betweenWaveTimer: TimeInterval = 3.5
    private var isWaveSpawning: Bool = false

    // 計時與節流
    private var lastUpdateTime: TimeInterval = 0
    private var uiSyncAccumulator: TimeInterval = 0
    private var lastAnxiousCueTime: TimeInterval = -10
    private var selectedPadID: Int?

    private struct PendingSpawnEvent {
        let spawnTime: TimeInterval
        let enemyType: EnemyType
        let hpScale: Double
    }

    init(
        viewModel: BattleViewModel,
        playerProfile: PlayerProfile,
        onVictory: @escaping (Int) -> Void
    ) {
        self.viewModel = viewModel
        self.playerProfile = playerProfile
        self.onVictory = onVictory
        super.init(size: Level1Config.sceneSize)
        self.scaleMode = .aspectFill
        self.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        self.backgroundColor = UIColor(red: 0.64, green: 0.77, blue: 0.45, alpha: 1)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        view.ignoresSiblingOrder = true
        setupSceneIfNeeded()
        startNewBattle()
    }

    private func setupSceneIfNeeded() {
        guard mapNode == nil else { return }

        addChild(worldNode)

        let map = Level1MapNode()
        worldNode.addChild(map)
        self.mapNode = map

        effectsLayer.zPosition = 150
        worldNode.addChild(effectsLayer)

        for padSpec in Level1Config.towerPads {
            let pad = TowerPadNode(spec: padSpec)
            worldNode.addChild(pad)
            towerPads.append(pad)
        }
    }

    // MARK: - Battle Lifecycle

    func restartLevel() {
        startNewBattle()
    }

    private func startNewBattle() {
        // 清除場上所有舊節點
        enemies.forEach { $0.removeFromParent() }
        enemies.removeAll()

        soldiers.forEach { $0.forceRemove() }
        soldiers.removeAll()

        projectiles.forEach { $0.removeFromParent() }
        projectiles.removeAll()

        effectsLayer.removeAllChildren()
        targetingHintNode?.removeFromParent()
        targetingHintNode = nil

        for pad in towerPads {
            pad.removeTower()
            pad.setSelected(false)
        }

        // 重設核心數值
        lives = Level1Config.initialLives
        gold = Level1Config.initialGold
        defeatedCount = 0
        speedMultiplier = 1
        isBattlePaused = false
        isBattleEnded = false
        rollingBoulderCooldown = 0
        reinforcementsCooldown = 0
        activeTargetingSkill = nil
        selectedPadID = nil

        currentWaveIndex = -1
        activeSpawners.removeAll()
        waveElapsed = 0
        betweenWaveTimer = 4.0
        isWaveSpawning = false
        lastUpdateTime = 0
        uiSyncAccumulator = 0
        lastAnxiousCueTime = -10

        worldNode.isPaused = false
        worldNode.speed = 1.0

        Task { @MainActor [weak self] in
            guard let self, let vm = self.viewModel else { return }
            vm.resetForNewBattle()
            vm.showBanner("第一關：竹林關口 — 準備迎敵！", duration: 2.0)
            vm.showGeneralCue(
                title: self.playerProfile.name,
                message: self.playerProfile.gender.openingCheerLine,
                mood: .cheer,
                duration: 2.5
            )
            if let tip = Level1Config.waves.first?.strategistTip {
                vm.showStrategistCue(message: tip, isFanWave: false, duration: 2.5)
            }
        }
    }

    // MARK: - Main Game Loop

    override func update(_ currentTime: TimeInterval) {
        guard !isBattleEnded else { return }

        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }

        let rawDt = min(0.05, max(0, currentTime - lastUpdateTime))
        lastUpdateTime = currentTime

        guard !isBattlePaused else { return }

        let dt = rawDt * Double(speedMultiplier)

        // 1. 更新主動技能冷卻
        if rollingBoulderCooldown > 0 {
            rollingBoulderCooldown = max(0, rollingBoulderCooldown - dt)
        }
        if reinforcementsCooldown > 0 {
            reinforcementsCooldown = max(0, reinforcementsCooldown - dt)
        }

        // 2. 更新波次出兵排程
        updateWaveScheduler(dt: dt)

        // 3. 更新防禦塔（射擊、冰霜光環與兵營開門出兵）
        for pad in towerPads {
            guard let tower = pad.builtTower else { continue }
            tower.update(
                dt: dt,
                enemies: enemies,
                sceneRoot: worldNode,
                effectsParent: effectsLayer,
                onSpawnProjectile: { [weak self] projectile in
                    guard let self else { return }
                    self.worldNode.addChild(projectile)
                    self.projectiles.append(projectile)
                },
                onSpawnSoldier: { [weak self] soldier in
                    guard let self else { return }
                    soldier.onEnemyDamaged = { [weak self] enemy, dmg, killed in
                        self?.handleEnemyDamaged(enemy: enemy, damage: dmg, killed: killed, isHeavy: false)
                    }
                    self.soldiers.append(soldier)
                }
            )
        }

        // 4. 更新場上小盾兵（兵營與援軍）
        soldiers.removeAll { $0.isDead || $0.parent == nil }
        for soldier in soldiers {
            soldier.update(dt: dt, enemies: enemies)
        }

        // 5. 更新投射物與命中結算（投石命中觸發輕微震屏）
        for projectile in projectiles {
            projectile.update(
                dt: dt,
                enemies: enemies,
                effectsParent: effectsLayer,
                onEnemyDamaged: { [weak self] enemy, dmg, killed, isHeavy in
                    self?.handleEnemyDamaged(enemy: enemy, damage: dmg, killed: killed, isHeavy: isHeavy)
                },
                onCameraShake: { [weak self] intensity in
                    self?.shakeCamera(intensity: intensity)
                }
            )
        }
        projectiles.removeAll { $0.hasImpacted || $0.parent == nil }

        // 6. 更新敵軍移動與漏怪判定
        var leakedEnemies: [EnemyNode] = []
        for enemy in enemies {
            enemy.update(dt: dt)
            if enemy.reachedGoal && !enemy.isDead {
                leakedEnemies.append(enemy)
            }
        }

        for leaked in leakedEnemies {
            handleEnemyLeak(leaked)
        }

        enemies.removeAll { $0.isDead || $0.reachedGoal || $0.parent == nil }

        // 7. 檢查是否通關（第 10 波全部生成且場上敵軍清空）
        checkVictoryCondition()

        // 8. 節流同步 HUD 狀態（每秒 ~10 次）
        uiSyncAccumulator += rawDt
        if uiSyncAccumulator >= 0.1 {
            uiSyncAccumulator = 0
            syncHUDToViewModel()
        }
    }

    // MARK: - Wave Management

    private func updateWaveScheduler(dt: TimeInterval) {
        if isWaveSpawning {
            waveElapsed += dt
            while let next = activeSpawners.first, next.spawnTime <= waveElapsed {
                activeSpawners.removeFirst()
                spawnEnemy(type: next.enemyType, hpScale: next.hpScale)
            }
            if activeSpawners.isEmpty {
                isWaveSpawning = false
                if currentWaveIndex + 1 < Level1Config.waves.count {
                    betweenWaveTimer = Level1Config.waves[currentWaveIndex + 1].preparationDelay
                }
            }
        } else {
            // 若仍有下一波，待場上敵軍清空後加速倒數，或按時間自然開波
            let nextIndex = currentWaveIndex + 1
            guard nextIndex < Level1Config.waves.count else { return }

            if enemies.isEmpty {
                betweenWaveTimer = min(betweenWaveTimer, 4.0)
            }

            betweenWaveTimer -= dt
            if betweenWaveTimer <= 0 {
                startWave(at: nextIndex)
            }
        }
    }

    private func startWave(at index: Int) {
        guard index >= 0 && index < Level1Config.waves.count else { return }
        currentWaveIndex = index
        let spec = Level1Config.waves[index]

        // 展開該波所有群組為排序後的出兵事件佇列
        var events: [PendingSpawnEvent] = []
        for group in spec.groups {
            for idx in 0..<group.count {
                let time = group.startDelay + TimeInterval(idx) * group.interval
                events.append(PendingSpawnEvent(spawnTime: time, enemyType: group.enemyType, hpScale: group.hpScale))
            }
        }
        events.sort { $0.spawnTime < $1.spawnTime }

        activeSpawners = events
        waveElapsed = 0
        isWaveSpawning = true

        let displayWave = index + 1
        let isBossWave = displayWave == Level1Config.totalWaves
        Task { @MainActor [weak self] in
            guard let self, let vm = self.viewModel else { return }
            vm.currentWave = displayWave
            vm.canCallNextWaveEarly = false
            vm.nextWaveCountdown = nil
            if isBossWave {
                vm.showBanner("最終波！首領「機關衝車王」來襲！", duration: 2.4)
            } else if displayWave > 1 {
                vm.showBanner("第 \(displayWave) 波敵軍逼近！", duration: 1.6)
            }
            if let tip = spec.strategistTip, displayWave > 1 {
                vm.showStrategistCue(message: tip, isFanWave: false, duration: 2.5)
            }
        }
    }

    func callNextWaveEarly() {
        guard !isBattleEnded && !isBattlePaused && !isWaveSpawning else { return }
        let nextIndex = currentWaveIndex + 1
        guard nextIndex < Level1Config.waves.count else { return }

        // 提前開波獎勵少量銅錢
        let bonus = max(5, Int(betweenWaveTimer.rounded()) * 2)
        gold += bonus
        SoundManager.shared.play(.towerSell)
        if let firstPoint = Level1Config.roadWaypoints.first {
            BattleEffects.spawnGoldPopup(in: effectsLayer, at: firstPoint, amount: bonus)
        }
        startWave(at: nextIndex)
        syncHUDToViewModel()
    }

    private func spawnEnemy(type: EnemyType, hpScale: Double) {
        let enemy = EnemyNode(type: type, waypoints: Level1Config.roadWaypoints, hpScale: hpScale)
        worldNode.addChild(enemy)
        enemies.append(enemy)
    }

    // MARK: - Combat Resolution

    private func handleEnemyDamaged(enemy: EnemyNode, damage: Int, killed: Bool, isHeavy: Bool) {
        guard damage > 0 else { return }
        BattleEffects.spawnDamageText(in: effectsLayer, at: enemy.position, amount: damage, isHeavy: isHeavy)

        if killed {
            defeatedCount += 1
            let reward = enemy.stats.goldReward
            gold += reward
            SoundManager.shared.play(.enemyDefeat)
            BattleEffects.spawnGoldPopup(in: effectsLayer, at: enemy.position, amount: reward)
            syncHUDToViewModel()
        }
    }

    private func handleEnemyLeak(_ enemy: EnemyNode) {
        enemy.blockingSoldier?.releaseTarget(enemy)
        enemy.removeFromParent()

        lives = max(0, lives - enemy.stats.gateDamage)
        SoundManager.shared.play(.gateLeakWarning)
        shakeCamera(intensity: enemy.stats.isBoss ? 14 : 7)

        let now = lastUpdateTime
        if lives > 0 && (now - lastAnxiousCueTime) >= 6.0 {
            lastAnxiousCueTime = now
            Task { @MainActor [weak self] in
                guard let self, let vm = self.viewModel else { return }
                vm.showGeneralCue(
                    title: self.playerProfile.name,
                    message: self.playerProfile.gender.anxiousLeakLine,
                    mood: .anxious,
                    duration: 2.5
                )
            }
        }

        if lives <= 0 {
            triggerDefeat()
        } else {
            syncHUDToViewModel()
        }
    }

    private func checkVictoryCondition() {
        guard !isBattleEnded else { return }
        let isLastWave = currentWaveIndex == Level1Config.waves.count - 1
        guard isLastWave && !isWaveSpawning && activeSpawners.isEmpty && enemies.isEmpty && lives > 0 else {
            return
        }
        triggerVictory()
    }

    private func triggerVictory() {
        isBattleEnded = true
        clearSelection()
        cancelTargetingSkill()
        SoundManager.shared.play(.victoryFanfare)
        let stars = Level1Config.calculateStars(remainingLives: lives)

        Task { @MainActor [weak self] in
            guard let self, let vm = self.viewModel else { return }
            vm.lives = self.lives
            vm.gold = self.gold
            vm.defeatedCount = self.defeatedCount
            vm.currentWave = Level1Config.totalWaves
            vm.showGeneralCue(
                title: self.playerProfile.name,
                message: self.playerProfile.gender.victoryCheerLine,
                mood: .victory,
                duration: 2.5
            )
            vm.phase = .victory(stars: stars)
            self.onVictory(stars)
        }
    }

    private func triggerDefeat() {
        isBattleEnded = true
        clearSelection()
        cancelTargetingSkill()
        worldNode.isPaused = true

        Task { @MainActor [weak self] in
            guard let self, let vm = self.viewModel else { return }
            vm.lives = 0
            vm.defeatedCount = self.defeatedCount
            vm.phase = .defeat
        }
    }

    // MARK: - Tower Actions (Build / Upgrade / Sell)

    func buildTower(_ type: TowerType, onPad padID: Int) {
        guard !isBattleEnded, let pad = towerPads.first(where: { $0.spec.id == padID }), pad.isEmpty else {
            return
        }
        guard gold >= type.buildCost else {
            Task { @MainActor [weak self] in
                self?.viewModel?.showBanner("銅錢不足，無法建造\(type.baseName)！", duration: 1.5)
            }
            return
        }

        gold -= type.buildCost
        let tower = TowerNode(padSpec: pad.spec, type: type)
        pad.attachTower(tower)
        SoundManager.shared.play(.towerBuild)
        clearSelection()
        syncHUDToViewModel()
    }

    func upgradeTower(onPad padID: Int) {
        guard !isBattleEnded,
              let pad = towerPads.first(where: { $0.spec.id == padID }),
              let tower = pad.builtTower,
              let upgradeCost = tower.stats.upgradeCost else {
            return
        }

        guard gold >= upgradeCost else {
            Task { @MainActor [weak self] in
                self?.viewModel?.showBanner("銅錢不足，無法升級！", duration: 1.5)
            }
            return
        }

        gold -= upgradeCost
        tower.upgrade()
        SoundManager.shared.play(.towerUpgrade)

        if tower.towerType == .arrow && tower.level == 3 {
            Task { @MainActor [weak self] in
                self?.viewModel?.showBanner("解鎖高階防禦塔：諸葛連弩！", duration: 2.2)
            }
        }

        clearSelection()
        syncHUDToViewModel()
    }

    func sellTower(onPad padID: Int) {
        guard !isBattleEnded,
              let pad = towerPads.first(where: { $0.spec.id == padID }),
              let tower = pad.builtTower else {
            return
        }

        let refund = tower.towerType.sellRefund(at: tower.level)
        gold += refund
        SoundManager.shared.play(.towerSell)
        BattleEffects.spawnGoldPopup(in: effectsLayer, at: pad.position, amount: refund)
        pad.removeTower()
        clearSelection()
        syncHUDToViewModel()
    }

    func clearSelection() {
        selectedPadID = nil
        for pad in towerPads {
            pad.setSelected(false)
        }
        Task { @MainActor [weak self] in
            self?.viewModel?.selectedPad = nil
        }
    }

    // MARK: - Active Skills（滾石術 & 召喚援軍）

    func handleSkillButtonTap(_ skill: ActiveSkillType) {
        guard !isBattleEnded && !isBattlePaused else { return }
        guard isSkillReady(skill) else { return }

        // 若已在瞄準同一個技能，再次點擊即自動鎖定最前線施放（單手快速施法）
        if activeTargetingSkill == skill {
            let autoTarget = bestAutoTargetPoint(for: skill)
            castSkill(skill, at: autoTarget)
            return
        }

        clearSelection()
        activeTargetingSkill = skill
        showTargetingHint(for: skill)
        Task { @MainActor [weak self] in
            self?.viewModel?.targetingSkill = skill
        }
    }

    func cancelTargetingSkill() {
        activeTargetingSkill = nil
        targetingHintNode?.removeFromParent()
        targetingHintNode = nil
        Task { @MainActor [weak self] in
            self?.viewModel?.targetingSkill = nil
        }
    }

    private func isSkillReady(_ skill: ActiveSkillType) -> Bool {
        switch skill {
        case .rollingBoulder: return rollingBoulderCooldown <= 0.05
        case .summonReinforcements: return reinforcementsCooldown <= 0.05
        }
    }

    private func castSkill(_ skill: ActiveSkillType, at rawPoint: CGPoint) {
        guard isSkillReady(skill) else { return }
        cancelTargetingSkill()

        // 諸葛亮軍師揮扇閃現演出（方案 A，2.5 秒自動淡出）
        Task { @MainActor [weak self] in
            self?.viewModel?.showStrategistCue(
                message: skill.castVoiceLine,
                isFanWave: true,
                duration: 2.5
            )
        }

        switch skill {
        case .rollingBoulder:
            rollingBoulderCooldown = ActiveSkillType.rollingBoulder.cooldown
            let impactPoint = nearestRoadPoint(to: rawPoint)
            BattleEffects.playRollingBoulderSkill(
                in: effectsLayer,
                target: impactPoint,
                radius: ActiveSkillType.boulderRadius
            ) { [weak self] in
                guard let self else { return }
                SoundManager.shared.play(.skillRollingBoulder)
                self.shakeCamera(intensity: 11)
                for enemy in self.enemies where !enemy.isDead && !enemy.reachedGoal {
                    let dist = hypot(enemy.position.x - impactPoint.x, enemy.position.y - impactPoint.y)
                    if dist <= ActiveSkillType.boulderRadius + enemy.stats.bodyRadius {
                        let res = enemy.takeDamage(ActiveSkillType.boulderDamage, ignoreArmor: true)
                        self.handleEnemyDamaged(enemy: enemy, damage: res.appliedDamage, killed: res.killed, isHeavy: true)
                    }
                }
            }

        case .summonReinforcements:
            reinforcementsCooldown = ActiveSkillType.summonReinforcements.cooldown
            SoundManager.shared.play(.skillReinforcements)
            let summonCenter = nearestRoadPoint(to: rawPoint)
            BattleEffects.spawnSummonCircle(in: effectsLayer, at: summonCenter)

            let offsets = [CGPoint(x: -26, y: 10), CGPoint(x: 26, y: -10)]
            for offset in offsets.prefix(ActiveSkillType.reinforcementCount) {
                let rally = CGPoint(x: summonCenter.x + offset.x, y: summonCenter.y + offset.y)
                let soldier = SoldierNode(
                    rallyPoint: rally,
                    maxHP: ActiveSkillType.reinforcementHP,
                    damage: ActiveSkillType.reinforcementDamage,
                    isTemporaryReinforcement: true,
                    duration: ActiveSkillType.reinforcementDuration
                )
                soldier.onEnemyDamaged = { [weak self] enemy, dmg, killed in
                    self?.handleEnemyDamaged(enemy: enemy, damage: dmg, killed: killed, isHeavy: false)
                }
                worldNode.addChild(soldier)
                soldiers.append(soldier)
            }
        }

        syncHUDToViewModel()
    }

    private func bestAutoTargetPoint(for skill: ActiveSkillType) -> CGPoint {
        if let leadingEnemy = enemies
            .filter({ !$0.isDead && !$0.reachedGoal })
            .max(by: { $0.progressDistance < $1.progressDistance }) {
            return leadingEnemy.position
        }
        // 場上無敵人時，預設施放於跨溪木橋要衝
        return Level1Config.bridgeCenter
    }

    private func showTargetingHint(for skill: ActiveSkillType) {
        targetingHintNode?.removeFromParent()
        let hint = SKShapeNode(circleOfRadius: skill == .rollingBoulder ? ActiveSkillType.boulderRadius : 85)
        hint.position = bestAutoTargetPoint(for: skill)
        hint.fillColor = skill == .rollingBoulder
            ? UIColor(red: 1.0, green: 0.42, blue: 0.14, alpha: 0.18)
            : UIColor(red: 1.0, green: 0.84, blue: 0.28, alpha: 0.18)
        hint.strokeColor = skill == .rollingBoulder
            ? UIColor(red: 1.0, green: 0.65, blue: 0.22, alpha: 0.9)
            : UIColor(red: 1.0, green: 0.90, blue: 0.45, alpha: 0.9)
        hint.lineWidth = 4
        hint.zPosition = 145
        hint.run(SKAction.repeatForever(SKAction.sequence([
            SKAction.scale(to: 1.06, duration: 0.45),
            SKAction.scale(to: 0.96, duration: 0.45)
        ])))
        effectsLayer.addChild(hint)
        targetingHintNode = hint
    }

    /// 計算距離觸碰點最近的山道座標（確保援軍與滾石落在有效行軍線上）
    private func nearestRoadPoint(to point: CGPoint) -> CGPoint {
        let waypoints = Level1Config.roadWaypoints
        guard waypoints.count >= 2 else { return point }

        var bestPoint = waypoints[0]
        var bestDist = CGFloat.greatestFiniteMagnitude

        for idx in 0..<(waypoints.count - 1) {
            let a = waypoints[idx]
            let b = waypoints[idx + 1]
            let abx = b.x - a.x
            let aby = b.y - a.y
            let lenSq = abx * abx + aby * aby
            guard lenSq > 0.001 else { continue }
            let t = max(0, min(1, ((point.x - a.x) * abx + (point.y - a.y) * aby) / lenSq))
            let proj = CGPoint(x: a.x + abx * t, y: a.y + aby * t)
            let dist = hypot(point.x - proj.x, point.y - proj.y)
            if dist < bestDist {
                bestDist = dist
                bestPoint = proj
            }
        }
        return bestPoint
    }

    // MARK: - Pause & Speed Controls

    func setPaused(_ paused: Bool) {
        guard !isBattleEnded else { return }
        isBattlePaused = paused
        worldNode.isPaused = paused
        Task { @MainActor [weak self] in
            self?.viewModel?.phase = paused ? .paused : .playing
        }
    }

    func toggleSpeed() {
        guard !isBattleEnded else { return }
        speedMultiplier = speedMultiplier == 1 ? 2 : 1
        worldNode.speed = CGFloat(speedMultiplier)
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.viewModel?.speedMultiplier = self.speedMultiplier
        }
    }

    // MARK: - Touch Interaction

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isBattleEnded && !isBattlePaused, let touch = touches.first else { return }
        let location = touch.location(in: worldNode)

        if let skill = activeTargetingSkill {
            castSkill(skill, at: location)
            return
        }

        // 檢查是否點擊任意圓形造塔位（含放大熱區與右側橋邊塔位）
        let hitPad = towerPads
            .compactMap { pad -> (TowerPadNode, CGFloat)? in
                guard let dist = pad.tapDistance(to: location) else { return nil }
                return (pad, dist)
            }
            .min(by: { $0.1 < $1.1 })?
            .0

        if let tappedPad = hitPad {
            selectPad(tappedPad)
        } else {
            clearSelection()
        }
    }

    private func selectPad(_ pad: TowerPadNode) {
        selectedPadID = pad.spec.id
        for item in towerPads {
            item.setSelected(item.spec.id == pad.spec.id)
        }

        let normalized = normalizedViewPoint(forScenePoint: pad.position)
        let info = SelectedPadInfo(
            padID: pad.spec.id,
            screenNormalizedPoint: normalized,
            towerType: pad.builtTower?.towerType,
            towerLevel: pad.builtTower?.level ?? 0,
            sellRefund: pad.builtTower.map { $0.towerType.sellRefund(at: $0.level) } ?? 0
        )
        Task { @MainActor [weak self] in
            self?.viewModel?.selectedPad = info
        }
    }

    private func normalizedViewPoint(forScenePoint scenePoint: CGPoint) -> CGPoint {
        guard let view else { return CGPoint(x: 0.5, y: 0.5) }
        let viewPoint = convertPoint(toView: scenePoint)
        let width = max(1, view.bounds.width)
        let height = max(1, view.bounds.height)
        return CGPoint(
            x: max(0.08, min(0.92, viewPoint.x / width)),
            y: max(0.12, min(0.88, viewPoint.y / height))
        )
    }

    // MARK: - Camera Feedback & HUD Sync

    private func shakeCamera(intensity: CGFloat) {
        worldNode.removeAction(forKey: "shake")
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -intensity, y: intensity * 0.5, duration: 0.04),
            SKAction.moveBy(x: intensity * 2, y: -intensity, duration: 0.04),
            SKAction.moveBy(x: -intensity * 1.5, y: intensity * 0.5, duration: 0.04),
            SKAction.move(to: .zero, duration: 0.04)
        ])
        worldNode.run(shake, withKey: "shake")
    }

    private func syncHUDToViewModel() {
        let livesSnapshot = lives
        let goldSnapshot = gold
        let defeatedSnapshot = defeatedCount
        let boulderCD = rollingBoulderCooldown
        let reinforceCD = reinforcementsCooldown
        let displayWave = max(1, currentWaveIndex + 1)
        let canEarlyCall = !isWaveSpawning && (currentWaveIndex + 1 < Level1Config.waves.count) && !isBattleEnded
        let countdown = canEarlyCall ? max(1, Int(ceil(betweenWaveTimer))) : nil

        Task { @MainActor [weak self] in
            guard let vm = self?.viewModel else { return }
            vm.lives = livesSnapshot
            vm.gold = goldSnapshot
            vm.defeatedCount = defeatedSnapshot
            vm.currentWave = displayWave
            vm.rollingBoulderCooldown = boulderCD
            vm.reinforcementsCooldown = reinforceCD
            vm.canCallNextWaveEarly = canEarlyCall
            vm.nextWaveCountdown = countdown
        }
    }
}
