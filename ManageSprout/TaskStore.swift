// TaskStore - Central state manager using @Observable macro
// Source: @Observable macro for SwiftUI state management
// - https://developer.apple.com/documentation/observation/observable()
// - https://developer.apple.com/documentation/swiftui/managing-model-data-in-your-app
// Source: SwiftData FetchDescriptor and #Predicate
// - https://developer.apple.com/documentation/swiftdata/fetchdescriptor
// - https://developer.apple.com/documentation/foundation/predicate
// Source: refreshID pattern for triggering SwiftUI updates from @Observable methods
// - https://www.hackingwithswift.com/quick-start/swiftdata/how-to-use-observable-with-swiftdata

import SwiftUI
import SwiftData

@Observable
final class TaskStore {
    var totalPoints: Int = 0
    var lastCompletedTask: TaskItem?
    var showConfetti: Bool = false
    var profile: UserProfile
    var showMilestone: Bool = false
    var milestoneIncentive: Incentive?
    var refreshID: Int = 0

    private var modelContext: ModelContext

    // Source: SwiftData ModelContext and FetchDescriptor
    // - https://developer.apple.com/documentation/swiftdata/modelcontext
    // - https://developer.apple.com/documentation/swiftdata/fetchdescriptor
    init(modelContext: ModelContext) {
        self.modelContext = modelContext

        let descriptor = FetchDescriptor<UserProfile>()
        if let existing = try? modelContext.fetch(descriptor).first {
            self.profile = existing
        } else {
            let newProfile = UserProfile()
            modelContext.insert(newProfile)
            try? modelContext.save()
            self.profile = newProfile
        }

        recalculatePoints()
    }

    // Source: FetchDescriptor with SortDescriptor for sorted queries
    // - https://developer.apple.com/documentation/swiftdata/fetchdescriptor
    // - https://developer.apple.com/documentation/foundation/sortdescriptor
    func allTasks() -> [TaskItem] {
        _ = refreshID
        let descriptor = FetchDescriptor<TaskItem>(
            sortBy: [SortDescriptor(\.from)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    // Source: #Predicate macro for type-safe SwiftData filtering
    // - https://developer.apple.com/documentation/foundation/predicate
    // - https://developer.apple.com/documentation/swiftdata/fetchdescriptor
    func tasks(for date: Date) -> [TaskItem] {
        _ = refreshID
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            return []
        }
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { task in
                task.from >= startOfDay && task.from < endOfDay
            },
            sortBy: [SortDescriptor(\.from)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func hasItems(on date: Date) -> Bool {
        !tasks(for: date).isEmpty
    }

    // Source: ModelContext.insert() and .save() for SwiftData persistence
    // - https://developer.apple.com/documentation/swiftdata/modelcontext/insert(_:)
    func addTask(_ task: TaskItem) {
        modelContext.insert(task)
        try? modelContext.save()
        refreshID += 1
    }

    func toggleTask(_ task: TaskItem) {
        if task.isCompleted {
            uncompleteTask(task)
        } else {
            completeTask(task)
        }
    }

    // Source: DispatchQueue.main.asyncAfter for delayed UI reset (self-implemented)
    // - https://developer.apple.com/documentation/dispatch/dispatchqueue/1452876-asyncafter
    func completeTask(_ task: TaskItem) {
        guard !task.isCompleted else { return }
        task.isCompleted = true
        task.completedAt = Date()
        try? modelContext.save()

        let previousPoints = totalPoints
        recalculatePoints()

        lastCompletedTask = task
        showConfetti = true

        checkMilestone(previousPoints: previousPoints)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.showConfetti = false
        }
        refreshID += 1
    }

    func uncompleteTask(_ task: TaskItem) {
        guard task.isCompleted else { return }
        task.isCompleted = false
        task.completedAt = nil
        try? modelContext.save()
        recalculatePoints()
        validateEquippedRewards()
        refreshID += 1
    }

    // Source: DateFormatter for subtitle generation (self-implemented)
    // - https://developer.apple.com/documentation/foundation/dateformatter
    func updateTask(_ task: TaskItem, title: String, taskDescription: String, from: Date, to: Date, colorName: String, points: Int) {
        task.title = title
        task.taskDescription = taskDescription
        task.from = from
        task.to = to
        task.colorName = colorName
        task.points = points
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mma"
        task.subtitle = "\(formatter.string(from: from)) - \(formatter.string(from: to))"
        try? modelContext.save()
        refreshID += 1
    }

    // Source: ModelContext.delete() for SwiftData removal
    // - https://developer.apple.com/documentation/swiftdata/modelcontext/delete(_:)
    func deleteTask(_ task: TaskItem) {
        modelContext.delete(task)
        try? modelContext.save()
        recalculatePoints()
        refreshID += 1
    }

    // Source: #Predicate with reduce for aggregation (self-implemented)
    // - https://developer.apple.com/documentation/foundation/predicate
    func recalculatePoints() {
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.isCompleted }
        )
        let completed = (try? modelContext.fetch(descriptor)) ?? []
        totalPoints = completed.reduce(0) { $0 + $1.points }
    }

    // MARK: - Profile

    // Unequips rewards the user can no longer afford (self-implemented)
    private func validateEquippedRewards() {
        if let icon = profile.selectedIcon, totalPoints < icon.pointsRequired {
            profile.selectedIconId = "seedling"
        }
        if let banner = profile.selectedBanner, totalPoints < banner.pointsRequired {
            profile.selectedBannerId = ""
        }
        try? modelContext.save()
    }

    // Source: SwiftData model property mutation + save (self-implemented)
    // - https://developer.apple.com/documentation/swiftdata/modelcontext
    func equipReward(_ reward: Reward) {
        guard totalPoints >= reward.pointsRequired else { return }
        switch reward.type {
        case .icon:
            profile.selectedIconId = reward.id
        case .banner:
            profile.selectedBannerId = reward.id
        }
        try? modelContext.save()
    }

    // MARK: - Incentives

    func addIncentive(name: String, emoji: String) {
        let incentive = Incentive(name: name, emoji: emoji)
        profile.incentives.append(incentive)
        try? modelContext.save()
    }

    func removeIncentive(_ incentive: Incentive) {
        profile.incentives.removeAll { $0.id == incentive.id }
        modelContext.delete(incentive)
        try? modelContext.save()
    }

    // MARK: - Milestones

    // Milestone detection with modular arithmetic (self-implemented)
    private func checkMilestone(previousPoints: Int) {
        let previousMilestone = (previousPoints / 25) * 25
        let currentMilestone = (totalPoints / 25) * 25

        if currentMilestone > previousMilestone && !profile.incentives.isEmpty {
            let index = (currentMilestone / 25 - 1) % profile.incentives.count
            milestoneIncentive = profile.incentives[index]
            profile.lastMilestone = currentMilestone
            try? modelContext.save()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.showMilestone = true
            }
        }
    }
}
