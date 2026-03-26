// WeekView - Row of day cells for a single week
// Tutorial base: https://www.youtube.com/watch?v=6qiagpcrOnU (sudocodee)

import SwiftUI

struct WeekView: View {
    let week: Week
    var taskStore: TaskStore
    @Binding var selectedDate: Date?

    var body: some View {
        HStack(spacing: .zero) {
            ForEach(week.days, id: \.self) { date in
                DayView(
                    date: date,
                    hasItems: taskStore.hasItems(on: date),
                    selectedDate: $selectedDate
                )
                if week.days.last != date {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
    }
}
