// DayTasksPopupView - Popup sheet showing tasks for a selected day (self-implemented)
// Source: .presentationDetents for resizable bottom sheets
// - https://developer.apple.com/documentation/swiftui/view/presentationdetents(_:)
// Source: SwiftUI List and Menu for task actions
// - https://developer.apple.com/documentation/swiftui/list
// - https://developer.apple.com/documentation/swiftui/menu

import SwiftUI

struct DayTasksPopupView: View {
    let date: Date
    var taskStore: TaskStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAddTask = false
    @State private var taskToEdit: TaskItem?

    private var tasks: [TaskItem] {
        taskStore.tasks(for: date)
    }

    private var dateTitle: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }

    var body: some View {
        NavigationStack {
            Group {
                if tasks.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "tray")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No tasks for this day")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Button {
                            showAddTask = true
                        } label: {
                            Label("Add Task", systemImage: "plus.circle.fill")
                                .font(.body.weight(.semibold))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(.blue)
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    List {
                        ForEach(tasks) { task in
                            HStack(spacing: 12) {
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        taskStore.toggleTask(task)
                                    }
                                } label: {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(task.isCompleted ? .green : .gray)
                                        .font(.title3)
                                }
                                .buttonStyle(.plain)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(task.title)
                                        .font(.headline)
                                        .strikethrough(task.isCompleted)
                                        .foregroundStyle(task.isCompleted ? .secondary : .primary)
                                    Text(task.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                HStack(spacing: 2) {
                                    Text("\(task.points)")
                                        .font(.subheadline.weight(.semibold))
                                    Image(systemName: "star.fill")
                                        .font(.caption)
                                }
                                .foregroundStyle(.orange)

                                Menu {
                                    Button {
                                        taskToEdit = task
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    Button(role: .destructive) {
                                        withAnimation {
                                            taskStore.deleteTask(task)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                } label: {
                                    Image(systemName: "ellipsis")
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                        .frame(width: 30, height: 30)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle(dateTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                if !tasks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showAddTask = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView(taskStore: taskStore, initialDate: date)
            }
            .sheet(item: $taskToEdit) { task in
                EditTaskView(taskStore: taskStore, task: task)
            }
        }
    }
}
