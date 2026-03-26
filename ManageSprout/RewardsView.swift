// RewardsView - Displays unlockable icons/banners with equip functionality (self-implemented)
// Source: LazyVGrid for adaptive grid layout
// - https://developer.apple.com/documentation/swiftui/lazyvgrid
// Source: .symbolEffect(.bounce) for icon animation
// - https://developer.apple.com/documentation/swiftui/view/symboleffect(_:options:value:)
// Inspired by Sprout app reward system pattern

import SwiftUI

struct RewardsView: View {
    var taskStore: TaskStore

    var iconRewards: [Reward] {
        Reward.allRewards.filter { $0.type == .icon }
    }

    var bannerRewards: [Reward] {
        Reward.allRewards.filter { $0.type == .banner }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Your Points")
                            .font(.headline)
                        Text("\(taskStore.totalPoints)")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundStyle(.green)
                            .contentTransition(.numericText())
                            .animation(.snappy, value: taskStore.totalPoints)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Profile Icons")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 16) {
                            ForEach(iconRewards) { reward in
                                RewardCard(
                                    reward: reward,
                                    totalPoints: taskStore.totalPoints,
                                    isEquipped: taskStore.profile.selectedIconId == reward.id
                                )
                                .onTapGesture {
                                    if taskStore.totalPoints >= reward.pointsRequired {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            taskStore.equipReward(reward)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Banners")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 16) {
                            ForEach(bannerRewards) { reward in
                                RewardCard(
                                    reward: reward,
                                    totalPoints: taskStore.totalPoints,
                                    isEquipped: taskStore.profile.selectedBannerId == reward.id
                                )
                                .onTapGesture {
                                    if taskStore.totalPoints >= reward.pointsRequired {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            taskStore.equipReward(reward)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Rewards")
        }
    }
}

// Source: .symbolEffect(.bounce) for equip animation, .spring for tap feedback
// - https://developer.apple.com/documentation/swiftui/view/symboleffect(_:options:value:)
// - https://developer.apple.com/documentation/swiftui/animation/spring(response:dampingfraction:blendduration:)
struct RewardCard: View {
    let reward: Reward
    let totalPoints: Int
    var isEquipped: Bool = false

    var isUnlocked: Bool {
        totalPoints >= reward.pointsRequired
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isEquipped ? Color.blue.opacity(0.25) : (isUnlocked ? Color.green.opacity(0.2) : Color.gray.opacity(0.2)))
                    .frame(width: 70, height: 70)
                    .overlay(
                        Circle()
                            .stroke(isEquipped ? Color.blue : Color.clear, lineWidth: 3)
                    )

                Image(systemName: reward.iconName)
                    .font(.system(size: 35))
                    .foregroundStyle(isUnlocked ? .green : .gray)
                    .symbolEffect(.bounce, value: isEquipped)
            }

            Text(reward.name)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text("\(reward.pointsRequired) pts")
                .font(.caption2)
                .foregroundStyle(.secondary)

            if isEquipped {
                Text("Equipped")
                    .font(.caption2.bold())
                    .foregroundStyle(.blue)
            } else if isUnlocked {
                Text("Tap to equip")
                    .font(.caption2)
                    .foregroundStyle(.green)
            } else {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.gray)
                    .font(.caption)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.background)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .opacity(isUnlocked ? 1.0 : 0.6)
    }
}
