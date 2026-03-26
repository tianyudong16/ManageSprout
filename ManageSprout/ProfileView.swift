// ProfileView - User profile with equipped rewards and custom incentive management (self-implemented)
// Source: LinearGradient for banner display
// - https://developer.apple.com/documentation/swiftui/lineargradient
// Source: .presentationDetents for add-incentive sheet
// - https://developer.apple.com/documentation/swiftui/view/presentationdetents(_:)

import SwiftUI

struct ProfileView: View {
    var taskStore: TaskStore
    @State private var newIncentiveName = ""
    @State private var newIncentiveEmoji = ""
    @State private var showAddIncentive = false

    private let emojiOptions = ["☕️", "🍪", "🎮", "📺", "🍕", "🎵", "🛍️", "🧁", "🏖️", "📖"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeader
                    equippedSection
                    incentivesSection
                }
                .padding(.vertical)
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showAddIncentive) {
                addIncentiveSheet
            }
        }
    }

    // MARK: - Profile Header
    // Source: LinearGradient for banner, Circle + shadow for avatar (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/lineargradient
    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                if let banner = taskStore.profile.selectedBanner {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 120)
                        .overlay {
                            Image(systemName: banner.iconName)
                                .font(.system(size: 40))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 120)
                        .overlay {
                            Text("No banner equipped")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                }

                VStack {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color(.systemBackground))
                            .frame(width: 80, height: 80)
                            .shadow(radius: 4)
                        if let icon = taskStore.profile.selectedIcon {
                            Image(systemName: icon.iconName)
                                .font(.system(size: 36))
                                .foregroundStyle(.green)
                        }
                    }
                    .offset(y: 40)
                }
            }
            .padding(.horizontal)

            VStack(spacing: 4) {
                Text("\(taskStore.totalPoints) pts")
                    .font(.title2.bold())
                    .foregroundStyle(.green)
                Text("Total Points Earned")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 44)
        }
    }

    // MARK: - Equipped Section

    private var equippedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipped")
                .font(.headline)
                .padding(.horizontal)

            HStack(spacing: 16) {
                equippedCard(
                    label: "Icon",
                    reward: taskStore.profile.selectedIcon,
                    placeholder: "leaf.fill"
                )
                equippedCard(
                    label: "Banner",
                    reward: taskStore.profile.selectedBanner,
                    placeholder: "rectangle.fill"
                )
            }
            .padding(.horizontal)

            Text("Tap rewards in the Rewards tab to equip them.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
    }

    // Source: SF Symbols for placeholder icons (self-implemented)
    // - https://developer.apple.com/sf-symbols/
    private func equippedCard(label: String, reward: Reward?, placeholder: String) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(reward != nil ? Color.green.opacity(0.15) : Color.gray.opacity(0.1))
                    .frame(width: 56, height: 56)
                Image(systemName: reward?.iconName ?? placeholder)
                    .font(.system(size: 24))
                    .foregroundStyle(reward != nil ? .green : .gray)
            }
            Text(reward?.name ?? "None")
                .font(.caption)
                .fontWeight(.medium)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - Incentives Section

    private var incentivesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("My Rewards")
                    .font(.headline)
                Spacer()
                Button {
                    showAddIncentive = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.blue)
                }
            }
            .padding(.horizontal)

            Text("Add your favorite treats or activities. You'll earn one every 25 points!")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            if taskStore.profile.incentives.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "gift")
                        .font(.system(size: 32))
                        .foregroundStyle(.secondary)
                    Text("No rewards yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Add things you enjoy as motivation!")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(taskStore.profile.incentives) { incentive in
                    HStack(spacing: 12) {
                        Text(incentive.emoji)
                            .font(.title2)
                        Text(incentive.name)
                            .font(.body)
                        Spacer()
                        Button {
                            withAnimation {
                                taskStore.removeIncentive(incentive)
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
            }
        }
    }

    // MARK: - Add Incentive Sheet
    // Source: SwiftUI Form with .presentationDetents (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/form
    // - https://developer.apple.com/documentation/swiftui/view/presentationdetents(_:)
    private var addIncentiveSheet: some View {
        NavigationStack {
            Form {
                Section("What's your reward?") {
                    TextField("e.g., Cup of coffee, YouTube break", text: $newIncentiveName)
                }
                Section("Pick an emoji") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(emojiOptions, id: \.self) { emoji in
                                Text(emoji)
                                    .font(.title)
                                    .padding(8)
                                    .background(
                                        Circle()
                                            .fill(newIncentiveEmoji == emoji ? Color.blue.opacity(0.2) : Color.clear)
                                    )
                                    .onTapGesture {
                                        newIncentiveEmoji = emoji
                                    }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Add Reward")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        resetIncentiveForm()
                        showAddIncentive = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let emoji = newIncentiveEmoji.isEmpty ? "🎁" : newIncentiveEmoji
                        taskStore.addIncentive(name: newIncentiveName.trimmingCharacters(in: .whitespaces), emoji: emoji)
                        resetIncentiveForm()
                        showAddIncentive = false
                    }
                    .disabled(newIncentiveName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func resetIncentiveForm() {
        newIncentiveName = ""
        newIncentiveEmoji = ""
    }
}
