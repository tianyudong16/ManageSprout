// TimelineView - 24-hour vertical timeline with task blocks
// Tutorial base: https://www.youtube.com/watch?v=6qiagpcrOnU (sudocodee)
// Source: Custom offset/height calculations for timeline positioning (self-implemented)
// Source: .spring animation for task completion toggle
// - https://developer.apple.com/documentation/swiftui/animation/spring(response:dampingfraction:blendduration:)
// Source: SwiftUI Menu for contextual edit/delete actions
// - https://developer.apple.com/documentation/swiftui/menu

import SwiftUI

enum TimelineItemStyle {
    case compact, full
}

struct TimelineView: View {
    let day: Date
    var taskStore: TaskStore
    let style: TimelineItemStyle
    @State private var taskToEdit: TaskItem?

    var body: some View {
        VStack(spacing: .zero) {
            ForEach(0..<(24 * Int(Constants.hourDivisionCount)), id: \.self) { hour in
                Rectangle()
                    .stroke(style: .init(lineWidth: 0.25))
                    .fill(.gray)
                    .frame(height: Constants.hourHeight / Constants.hourDivisionCount)
                    .frame(maxWidth: .infinity)
            }
        }
        .overlay {
            ZStack(alignment: .top) {
                ForEach(itemsForDay()) { item in
                    VStack(spacing: .zero) {
                        switch style {
                        case .compact:
                            compactItemView(for: item)
                        case .full:
                            fullItemView(for: item)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: max(1, calculateHeight(for: item) - 4))
                    .background(item.color.mix(with: .white, by: item.isCompleted ? 0.7 : 0.4))
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .circular)
                            .stroke(item.isCompleted ? .gray : item.color)
                    )
                    .padding(.all, 2)
                    .padding(.top, calculateOffset(for: item))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .sheet(item: $taskToEdit) { task in
            EditTaskView(taskStore: taskStore, task: task)
        }
    }

    // Source: .spring() animation for toggle feedback (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/animation/spring(response:dampingfraction:blendduration:)
    func compactItemView(for item: TaskItem) -> some View {
        HStack(spacing: 5) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 12))
                .foregroundStyle(item.isCompleted ? .green : item.color.mix(with: .black, by: 0.7))
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        taskStore.toggleTask(item)
                    }
                }
            Text(item.title)
                .font(.system(size: 12, weight: .medium))
                .strikethrough(item.isCompleted)
                .foregroundStyle(item.color.mix(with: .black, by: 0.7))
            Spacer()
        }
        .padding(.all, 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // Source: SwiftUI Menu for contextual actions, .strikethrough for completed state
    // - https://developer.apple.com/documentation/swiftui/menu
    // - https://developer.apple.com/documentation/swiftui/text/strikethrough(_:pattern:color:)
    func fullItemView(for item: TaskItem) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        taskStore.toggleTask(item)
                    }
                } label: {
                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18))
                        .foregroundStyle(item.isCompleted ? .green : item.color.mix(with: .black, by: 0.7))
                }
                .buttonStyle(.plain)

                Text(item.title)
                    .font(.system(size: 14, weight: .semibold))
                    .strikethrough(item.isCompleted)
                    .foregroundStyle(item.color.mix(with: .black, by: 0.7))

                Spacer()

                HStack(spacing: 3) {
                    Text("\(item.points)")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                }
                .foregroundStyle(.orange)

                Menu {
                    Button {
                        taskToEdit = item
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        withAnimation {
                            taskStore.deleteTask(item)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 11))
                        .foregroundStyle(item.color.mix(with: .black, by: 0.5))
                        .frame(width: 24, height: 24)
                }
                .padding(.trailing, 2)
            }
            .padding(.horizontal, 6)
            .padding(.top, 6)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(item.subtitle)
                .font(.system(size: 12, weight: .light))
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(item.color.mix(with: .black, by: 0.7))
                .padding(.bottom, 4)

            if !item.taskDescription.isEmpty {
                Text(item.taskDescription)
                    .font(.system(size: 11, weight: .regular))
                    .padding(.horizontal, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(item.color.mix(with: .black, by: 0.7))
            }
            Spacer()
        }
    }
}

extension TimelineView {
    // Source: TaskStore query filtered by day (self-implemented)
    func itemsForDay() -> [TaskItem] {
        taskStore.tasks(for: day)
    }

    // Tutorial base: Timeline offset/height math from sudocodee tutorial
    // - https://www.youtube.com/watch?v=6qiagpcrOnU
    func calculateOffset(for item: TaskItem) -> CGFloat {
        let startOfDay = Calendar.current.startOfDay(for: item.from)
        var elapsedTime = item.from.timeIntervalSince(startOfDay)
        // Clamp elapsed time to [0, 24h]
        elapsedTime = min(max(0, elapsedTime), 24 * 3600)
        let offset = CGFloat(elapsedTime) / 3600.0 * Constants.hourHeight
        if !offset.isFinite || offset.isNaN { return 0 }
        return offset
    }

    func calculateHeight(for item: TaskItem) -> CGFloat {
        // Ensure end is not before start; clamp to zero minimum duration
        let duration = max(0, item.to.timeIntervalSince(item.from))
        let height = CGFloat(duration) / 3600.0 * Constants.hourHeight
        if !height.isFinite || height.isNaN { return 0 }
        return height
    }
}

