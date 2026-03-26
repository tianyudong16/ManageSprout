// MonthView - Single month grid with day tap popup
// Tutorial base: https://www.youtube.com/watch?v=6qiagpcrOnU (sudocodee)
// Source: .sheet(item:) with Date Identifiable extension (self-implemented)
// Source: .presentationDetents for half-screen sheets
// - https://developer.apple.com/documentation/swiftui/view/presentationdetents(_:)

import SwiftUI

struct MonthView: View {
    let month: Month
    var taskStore: TaskStore
    @Binding var selectedDay: Date?
    @State private var tappedDay: Date?

    var body: some View {
        VStack(spacing: .zero) {
            ForEach(month.weeks) { week in
                HStack(spacing: 0) {
                    ForEach(week.days, id: \.self) { day in
                        VStack {
                            Text(Calendar.dayNumber(from: day))
                                .background(
                                    Circle()
                                        .fill(.blue)
                                        .frame(width: 30, height: 30)
                                        .opacity(selectedDay == day ? 0.3 : 0)
                                )
                                .padding(.top)
                                .foregroundStyle(Calendar.isSameMonth(day, month.initializedDate) ? .primary : .tertiary)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background {
                            Rectangle()
                                .stroke(style: .init(lineWidth: 0.25))
                                .fill(.gray)
                        }
                        .onTapGesture {
                            selectedDay = day
                            tappedDay = day
                        }
                        .overlay {
                            VStack(spacing: 5) {
                                let items = taskStore.tasks(for: day)
                                ForEach(0..<3, id: \.self) { index in
                                    if index < items.count {
                                        minimalItemView(for: items[index])
                                            .padding(.horizontal, 5)
                                    }
                                }
                                Text("+\(items.count - 2)")
                                    .font(.caption2)
                                    .padding(.top, 4)
                                    .foregroundStyle(.secondary)
                                    .frame(height: 10)
                                    .opacity(items.count > 3 ? 1 : 0)
                                    .padding(.bottom, 10)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(.top, 46)
                        }
                    }
                }
            }
        }
        .sheet(item: $tappedDay) { day in
            DayTasksPopupView(date: day, taskStore: taskStore)
                .presentationDetents([.medium, .large])
        }
    }

    // Tutorial base: Minimal colored bar from sudocodee, completion gray added (self-implemented)
    // - https://www.youtube.com/watch?v=6qiagpcrOnU
    func minimalItemView(for item: TaskItem) -> some View {
        RoundedRectangle(cornerRadius: 24)
            .foregroundStyle(item.isCompleted ? .gray : item.color.mix(with: .black, by: 0.2))
            .frame(height: 5)
    }
}
