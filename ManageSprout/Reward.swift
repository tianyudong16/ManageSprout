// Reward - Unlockable icon/banner rewards with point thresholds (self-implemented)
// Source: SF Symbols for reward icons
// - https://developer.apple.com/sf-symbols/

import Foundation

struct Reward: Identifiable {
    let id: String
    let name: String
    let type: RewardType
    let pointsRequired: Int
    let iconName: String

    enum RewardType: String {
        case icon
        case banner
    }
}

extension Reward {
    static let allRewards: [Reward] = [
        Reward(id: "seedling", name: "Seedling", type: .icon, pointsRequired: 0, iconName: "leaf.fill"),
        Reward(id: "sprout", name: "Sprout", type: .icon, pointsRequired: 25, iconName: "leaf.circle.fill"),
        Reward(id: "bloom", name: "Bloom", type: .icon, pointsRequired: 75, iconName: "camera.macro"),
        Reward(id: "tree", name: "Mighty Tree", type: .icon, pointsRequired: 150, iconName: "tree.fill"),
        Reward(id: "banner_sunrise", name: "Sunrise", type: .banner, pointsRequired: 50, iconName: "sunrise.fill"),
        Reward(id: "banner_moon", name: "Moonlight", type: .banner, pointsRequired: 100, iconName: "moon.stars.fill"),
        Reward(id: "banner_sparkles", name: "Sparkles", type: .banner, pointsRequired: 200, iconName: "sparkles"),
    ]
}
