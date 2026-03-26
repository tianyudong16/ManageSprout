// TaskListView - Full task list with Incomplete/Completed sections (self-implemented)
// Source: SwiftUI List with sections, .onDelete, and swipe actions
// - https://developer.apple.com/documentation/swiftui/list
// - https://developer.apple.com/documentation/swiftui/foreach/ondelete(perform:)
// Source: SwiftUI Menu for edit/delete 3-dot actions
// - https://developer.apple.com/documentation/swiftui/menu

import SwiftUI

struct TaskListView: View {
    var taskStore: TaskStore
    @State private var showAddTask = false

    private var activeTasks: [TaskItem] {
        taskStore.allTasks().filter { !$0.isCompleted }
    }

    private var completedTasks: [TaskItem] {
        taskStore.allTasks().filter { $0.isCompleted }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Incomplete") {
                    if activeTasks.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.green)
                            Text("All tasks completed!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(activeTasks) { task in
                            TaskListRow(task: task, taskStore: taskStore)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                taskStore.deleteTask(activeTasks[index])
                            }
                        }
                    }
                }

                if !completedTasks.isEmpty {
                    Section("Completed") {
                        ForEach(completedTasks) { task in
                            TaskListRow(task: task, taskStore: taskStore)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                taskStore.deleteTask(completedTasks[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddTask = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView(taskStore: taskStore)
            }
        }
    }
}

struct TaskListRow: View {
    let task: TaskItem
    var taskStore: TaskStore
    @State private var showEdit = false

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }

    var body: some View {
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

                HStack(spacing: 8) {
                    Text(task.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(dateFormatter.string(from: task.from))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !task.taskDescription.isEmpty {
                    Text(task.taskDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Circle()
                    .fill(task.color)
                    .frame(width: 10, height: 10)
                HStack(spacing: 2) {
                    Text("\(task.points)")
                        .font(.subheadline.weight(.semibold))
                    Image(systemName: "star.fill")
                        .font(.caption2)
                }
                .foregroundStyle(.orange)
            }

            Menu {
                Button {
                    showEdit = true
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
        .sheet(isPresented: $showEdit) {
            EditTaskView(taskStore: taskStore, task: task)
        }
    }
}
