// ContentView - Root view that initializes TaskStore from SwiftData ModelContext
// Source: @Environment(\.modelContext) for SwiftData access
// - https://developer.apple.com/documentation/swiftdata/modelcontext

import SwiftUI
import SwiftData

struct ContentView: View {
    // Source: @Environment(\.modelContext) injects SwiftData context from .modelContainer
    // - https://developer.apple.com/documentation/swiftdata/modelcontext
    @Environment(\.modelContext) private var modelContext
    @State private var taskStore: TaskStore?

    var body: some View {
        Group {
            if let taskStore {
                MainTabView(taskStore: taskStore)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if taskStore == nil {
                taskStore = TaskStore(modelContext: modelContext)
            }
        }
    }
}
