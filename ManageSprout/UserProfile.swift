// UserProfile & Incentive - Persistent user data using SwiftData
// Source: SwiftData relationships and nested models
// - https://developer.apple.com/documentation/swiftdata
// - https://www.hackingwithswift.com/quick-start/swiftdata/how-to-create-one-to-many-relationships

import SwiftUI
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var selectedIconId: String
    var selectedBannerId: String
    var incentives: [Incentive]
    var lastMilestone: Int

    init() {
        self.id = UUID()
        self.selectedIconId = "seedling"
        self.selectedBannerId = ""
        self.incentives = []
        self.lastMilestone = 0
    }

    var selectedIcon: Reward? {
        Reward.allRewards.first { $0.id == selectedIconId }
    }

    var selectedBanner: Reward? {
        Reward.allRewards.first { $0.id == selectedBannerId }
    }
}

@Model
final class Incentive {
    var id: UUID
    var name: String
    var emoji: String

    init(name: String, emoji: String = "🎁") {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
    }
}
