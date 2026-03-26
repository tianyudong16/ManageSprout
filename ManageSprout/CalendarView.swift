// CalendarView - Main calendar with Day/Week/Month switching
// Tutorial base: https://www.youtube.com/watch?v=6qiagpcrOnU (sudocodee)
// Source: .sensoryFeedback for haptic feedback on task completion
// - https://www.hackingwithswift.com/quick-start/swiftui/how-to-add-haptic-effects-using-sensory-feedback
// Source: .contentTransition(.numericText()) for animated point counter
// - https://developer.apple.com/documentation/swiftui/view/contenttransition(_:)
// Source: NavigationStack and .sheet presentation
// - https://developer.apple.com/documentation/swiftui/navigationstack
// - https://developer.apple.com/documentation/swiftui/view/sheet(ispresented:ondismiss:content:)

import SwiftUI

enum Constants {
    static let hourHeight: CGFloat = 96
    static let hourDivisionCount: CGFloat = 4
}

enum CalendarType: Int {
    case day, week, month
}

struct CalendarView: View {
    var taskStore: TaskStore

    @State var visibleWeek: Week?
    @State var selectedDay: Date? = Date()
    @State var calendarType: CalendarType = .month
    @State var showAddTask = false

    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    HStack(alignment: .center) {
                        switch calendarType {
                        case .day:
                            if let selectedDay {
                                Text(title(for: selectedDay))
                                    .font(.headline)
                            }
                        case .week:
                            if let visibleWeek {
                                Text(title(for: visibleWeek))
                                    .font(.headline)
                            }
                        case .month:
                            if let day = visibleWeek?.days.first {
                                Text(Calendar.monthAndYear(from: day))
                                    .font(.headline)
                            }
                        }

                        Spacer()

                        Picker("", selection: $calendarType) {
                            Text("Day").tag(CalendarType.day)
                            Text("Week").tag(CalendarType.week)
                            Text("Month").tag(CalendarType.month)
                        }
                        .frame(width: 160)
                        .pickerStyle(.segmented)
                    }
                    .padding()

                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.orange)
                                .font(.caption)
                            Text("\(taskStore.totalPoints) pts")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .contentTransition(.numericText())
                                .animation(.snappy, value: taskStore.totalPoints)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(12)

                        Spacer()

                        Button {
                            showAddTask = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding(.horizontal)

                    switch calendarType {
                    case .day:
                        WeekCalendarView(
                            taskStore: taskStore,
                            selection: $selectedDay,
                            calendarType: $calendarType,
                            visibleWeek: $visibleWeek
                        )
                        .frame(height: 72)

                        DayTimelineView(day: selectedDay, style: .full, taskStore: taskStore)
                    case .week:
                        WeekCalendarView(
                            taskStore: taskStore,
                            selection: $selectedDay,
                            calendarType: $calendarType,
                            visibleWeek: $visibleWeek
                        )
                    case .month:
                        MonthCalendarView(
                            taskStore: taskStore,
                            selectedDay: $selectedDay,
                            visibleWeek: $visibleWeek
                        )
                    }
                }

                ConfettiView(isActive: taskStore.showConfetti)
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddTask) {
                AddTaskView(taskStore: taskStore, initialDate: selectedDay)
            }
            .sensoryFeedback(.success, trigger: taskStore.showConfetti) { _, newValue in
                newValue
            }
        }
    }
}

extension CalendarView {
    // Source: Calendar+Extension date formatting helpers from sudocodee tutorial
    // - https://www.youtube.com/watch?v=6qiagpcrOnU
    func title(for week: Week) -> String {
        var title = ""
        if let firstDay = week.days.first, let lastDay = week.days.last {
            title += Calendar.dayNumber(from: firstDay)
            title += " - \(Calendar.dayNumber(from: lastDay))"
            title += " \(Calendar.monthAndYear(from: lastDay))"
        }
        return title
    }

    func title(for date: Date) -> String {
        var title = ""
        title += Calendar.dayNumber(from: date)
        title += " \(Calendar.monthAndYear(from: date))"
        return title
    }
}
