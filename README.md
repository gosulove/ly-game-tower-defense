# 《萌將塔防》（LY Tower Defense）

原生 iOS 豎屏古風 Q 版塔防遊戲（Swift + SpriteKit + SwiftUI），目前包含完整專案架構、設計參考圖歸檔與第一關《竹林關口》MVP 可玩版本。

## 專案規格

- **引擎與框架**：Swift 5.9 + SpriteKit + SwiftUI
- **螢幕方向**：僅限豎屏（Portrait 9:16），支援 iPhone 與 iPad（`SKSceneScaleMode.aspectFill` + 左右出血區 + Dynamic Safe Area HUD）
- **遊戲內語言**：繁體中文
- **Bundle Identifier**：`com.leongyutrading.lygametowerdefense`
- **最低部署版本**：iOS 16.0+

## 快速開始（macOS + Xcode）

1. 安裝 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（如尚未安裝）：
   ```bash
   brew install xcodegen
   ```
2. 於專案根目錄生成 Xcode 專案檔：
   ```bash
   xcodegen generate
   ```
3. 開啟並於模擬器或實機執行：
   ```bash
   open LYTowerDefense.xcodeproj
   ```

## 目錄結構

- `shared-assets/design-refs/`：5 張跨平台共用高清設計參考圖
- `Docs/SPEC_LEVEL1.md`：第一關 MVP 完整規格書
- `Models/`：玩家存檔、防禦塔數值、敵軍資料、技能參數、第一關 10 波設定與戰鬥狀態管理
- `Nodes/`：SpriteKit 地圖、8 個固定造塔位、4 種防禦塔、小盾兵、5 種敵軍、投射物與飄字/技能特效
- `Scenes/`：`Level1Scene` 第一關核心戰鬥循環與操作互動
- `UI/`：SwiftUI 創角畫面、動態安全區 HUD、建塔/升級彈窗、軍師與將軍氣氛演出、暫停與結算介面
- `Assets.xcassets/`：AppIcon 與配色資源
