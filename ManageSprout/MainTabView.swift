// MainTabView - Tab navigation with milestone celebration sheet (self-implemented)
// Source: SwiftUI TabView
// - https://developer.apple.com/documentation/swiftui/tabview
// Source: Custom Binding for conditional sheet presentation
// - https://developer.apple.com/documentation/swiftui/binding

import SwiftUI

struct MainTabView: View {
    var taskStore: TaskStore

    var body: some View {
        TabView {
            CalendarView(taskStore: taskStore)
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }

            TaskListView(taskStore: taskStore)
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }

            RewardsView(taskStore: taskStore)
                .tabItem {
                    Label("Rewards", systemImage: "gift.fill")
                }

            ProfileView(taskStore: taskStore)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        // Source: Custom Binding(get:set:) for conditional sheet presentation (self-implemented)
        // - https://developer.apple.com/documentation/swiftui/binding/init(get:set:)
        .sheet(isPresented: Binding(
            get: { taskStore.showMilestone && taskStore.milestoneIncentive != nil },
            set: { taskStore.showMilestone = $0 }
        )) {
            if let incentive = taskStore.milestoneIncentive {
                MilestoneView(incentive: incentive, points: taskStore.totalPoints)
                    .presentationDetents([.medium])
            }
        }
    }
}
