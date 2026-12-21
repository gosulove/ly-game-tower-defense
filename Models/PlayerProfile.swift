import Foundation
import Combine

/// 玩家選擇的主公性別與稱號風格
public enum GeneralGender: String, Codable, CaseIterable, Identifiable {
    case male
    case female

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .male: return "男將軍"
        case .female: return "女將軍"
        }
    }

    public var traitBadge: String {
        switch self {
        case .male: return "攻守兼備"
        case .female: return "迅捷破敵"
        }
    }

    public var assetName: String {
        switch self {
        case .male: return "hero_male"
        case .female: return "hero_female"
        }
    }

    public var openingCheerLine: String {
        switch self {
        case .male: return "全軍列陣！誓死守住竹林關口！"
        case .female: return "將士聽令！絕不讓敵軍越雷池一步！"
        }
    }

    public var anxiousLeakLine: String {
        switch self {
        case .male: return "不好！有敵軍衝破防線逼近城門了！"
        case .female: return "糟了！快加強防線，別讓他們靠近城門！"
        }
    }

    public var victoryCheerLine: String {
        switch self {
        case .male: return "大獲全勝！竹林關口固若金湯！"
        case .female: return "大獲全勝！諸位將士辛苦了！"
        }
    }
}

/// 玩家持久化存檔資料
public struct PlayerProfile: Codable, Equatable {
    public var name: String
    public var gender: GeneralGender
    public var createdAt: Date
    public var bestStarsLevel1: Int
    public var totalGold: Int
    public var totalBadges: Int

    public init(
        name: String,
        gender: GeneralGender,
        createdAt: Date = Date(),
        bestStarsLevel1: Int = 0,
        totalGold: Int = 0,
        totalBadges: Int = 0
    ) {
        self.name = name
        self.gender = gender
        self.createdAt = createdAt
        self.bestStarsLevel1 = bestStarsLevel1
        self.totalGold = totalGold
        self.totalBadges = totalBadges
    }
}

/// 使用 UserDefaults 管理創角資料與通關紀錄
@MainActor
public final class PlayerProfileStore: ObservableObject {
    public static let storageKey = "ly_td_player_profile_v1"

    @Published public private(set) var profile: PlayerProfile?

    private let userDefaults: UserDefaults

    public var hasCompletedCharacterCreation: Bool {
        profile != nil
    }

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.profile = Self.load(from: userDefaults)
    }

    public func createProfile(name: String, gender: GeneralGender) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? Self.randomCommanderName(for: gender) : String(trimmed.prefix(10))
        var updated = profile ?? PlayerProfile(name: finalName, gender: gender)
        updated.name = finalName
        updated.gender = gender
        self.profile = updated
        persist(updated)
    }

    public func recordLevel1Victory(stars: Int, rewardGold: Int, rewardBadges: Int) {
        guard var current = profile else { return }
        current.bestStarsLevel1 = max(current.bestStarsLevel1, stars)
        current.totalGold += rewardGold
        current.totalBadges += rewardBadges
        self.profile = current
        persist(current)
    }

    public func resetProfile() {
        userDefaults.removeObject(forKey: Self.storageKey)
        self.profile = nil
    }

    private func persist(_ profile: PlayerProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            userDefaults.set(data, forKey: Self.storageKey)
        }
    }

    private static func load(from userDefaults: UserDefaults) -> PlayerProfile? {
        guard let data = userDefaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(PlayerProfile.self, from: data)
    }

    /// 隨機產生古風主公名號
    public static func randomCommanderName(for gender: GeneralGender) -> String {
        let maleNames = [
            "趙雲帆", "蕭鐵衣", "陸沉淵", "秦破虜", "周瑜亮",
            "關靖宇", "韓子驍", "沈長風", "顧懷安", "林嘯天",
            "燕歸塵", "墨千山"
        ]
        let femaleNames = [
            "花木嵐", "蘇錦書", "林清霜", "葉紅纓", "穆青鸞",
            "柳如煙", "顧明月", "唐婉兒", "秦若雪", "沈知秋",
            "慕容曦", "雲飛絮"
        ]
        let pool = gender == .male ? maleNames : femaleNames
        return pool.randomElement() ?? "竹林主公"
    }
}
