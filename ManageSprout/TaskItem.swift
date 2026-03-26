// TaskItem - Persistent task model using SwiftData @Model macro
// Source: SwiftData @Model and persistence
// - https://developer.apple.com/documentation/swiftdata
// - https://developer.apple.com/documentation/swiftdata/model()
// - https://www.hackingwithswift.com/quick-start/swiftdata/how-to-create-a-model

import SwiftUI
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var subtitle: String
    var taskDescription: String
    var from: Date
    var to: Date
    var colorName: String
    var isCompleted: Bool
    var completedAt: Date?
    var points: Int

    init(
        title: String,
        subtitle: String,
        taskDescription: String = "",
        from: Date,
        to: Date,
        colorName: String = "blue",
        points: Int = 5
    ) {
        self.id = UUID()
        self.title = title
        self.subtitle = subtitle
        self.taskDescription = taskDescription
        self.from = from
        self.to = to
        self.colorName = colorName
        self.isCompleted = false
        self.completedAt = nil
        self.points = points
    }

    // Source: Computed property mapping String to SwiftUI Color (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/color
    var color: Color {
        switch colorName {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "pink": return .pink
        case "purple": return .purple
        case "brown": return .brown
        case "yellow": return .yellow
        case "indigo": return .indigo
        case "gray": return .gray
        case "red": return .red
        default: return .blue
        }
    }
}
