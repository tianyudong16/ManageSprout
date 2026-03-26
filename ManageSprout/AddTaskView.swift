// AddTaskView - Form for creating new tasks (self-implemented)
// Source: SwiftUI Form, DatePicker, Stepper
// - https://developer.apple.com/documentation/swiftui/form
// - https://developer.apple.com/documentation/swiftui/datepicker
// - https://developer.apple.com/documentation/swiftui/stepper

import SwiftUI

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    var taskStore: TaskStore
    let initialDate: Date?

    @State private var title = ""
    @State private var taskDescription = ""
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var selectedColor = "blue"
    @State private var points = 5

    private let colorOptions = ["blue", "green", "orange", "pink", "purple", "brown", "yellow", "indigo", "red"]

    init(taskStore: TaskStore, initialDate: Date? = nil) {
        self.taskStore = taskStore
        self.initialDate = initialDate
        let base = initialDate ?? Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        let start = calendar.date(bySettingHour: max(hour, 8), minute: 0, second: 0, of: base) ?? base
        let end = calendar.date(byAdding: .hour, value: 1, to: start) ?? base
        _startDate = State(initialValue: start)
        _endDate = State(initialValue: end)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task Info") {
                    TextField("Title", text: $title)
                    TextField("Description (optional)", text: $taskDescription)
                }

                Section("Time") {
                    DatePicker("Start", selection: $startDate)
                    DatePicker("End", selection: $endDate)
                }

                Section("Points") {
                    Stepper("Points: \(points)", value: $points, in: 1...20)
                }

                Section("Color") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(colorOptions, id: \.self) { colorName in
                                Circle()
                                    .fill(colorFor(colorName))
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.primary, lineWidth: selectedColor == colorName ? 3 : 0)
                                    )
                                    .onTapGesture { selectedColor = colorName }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addTask()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    // Source: DateFormatter for subtitle, TaskStore.addTask for persistence (self-implemented)
    // - https://developer.apple.com/documentation/foundation/dateformatter
    private func addTask() {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mma"
        let subtitle = "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"

        let task = TaskItem(
            title: title.trimmingCharacters(in: .whitespaces),
            subtitle: subtitle,
            taskDescription: taskDescription,
            from: startDate,
            to: endDate,
            colorName: selectedColor,
            points: points
        )
        taskStore.addTask(task)
        dismiss()
    }

    // Source: String-to-Color mapping for color picker (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/color
    private func colorFor(_ name: String) -> Color {
        switch name {
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "pink": return .pink
        case "purple": return .purple
        case "brown": return .brown
        case "yellow": return .yellow
        case "indigo": return .indigo
        case "red": return .red
        default: return .blue
        }
    }
}
