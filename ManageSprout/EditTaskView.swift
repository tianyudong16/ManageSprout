// EditTaskView - Form for editing existing tasks with delete option (self-implemented)
// Source: SwiftUI Form and toolbar placement
// - https://developer.apple.com/documentation/swiftui/form
// - https://developer.apple.com/documentation/swiftui/toolbaritem

import SwiftUI

struct EditTaskView: View {
    @Environment(\.dismiss) private var dismiss
    var taskStore: TaskStore
    let task: TaskItem

    @State private var title: String
    @State private var taskDescription: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var selectedColor: String
    @State private var points: Int

    private let colorOptions = ["blue", "green", "orange", "pink", "purple", "brown", "yellow", "indigo", "red"]

    init(taskStore: TaskStore, task: TaskItem) {
        self.taskStore = taskStore
        self.task = task
        _title = State(initialValue: task.title)
        _taskDescription = State(initialValue: task.taskDescription)
        _startDate = State(initialValue: task.from)
        _endDate = State(initialValue: task.to)
        _selectedColor = State(initialValue: task.colorName)
        _points = State(initialValue: task.points)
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

                // Source: Button(role: .destructive) for red-styled delete
                // - https://developer.apple.com/documentation/swiftui/buttonrole/destructive
                Section {
                    Button(role: .destructive) {
                        taskStore.deleteTask(task)
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Delete Task", systemImage: "trash")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        taskStore.updateTask(
                            task,
                            title: title.trimmingCharacters(in: .whitespaces),
                            taskDescription: taskDescription,
                            from: startDate,
                            to: endDate,
                            colorName: selectedColor,
                            points: points
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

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
