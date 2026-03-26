// DayTimelineView - 24-hour scrollable timeline with hour labels
// Tutorial base: https://www.youtube.com/watch?v=6qiagpcrOnU (sudocodee)

import SwiftUI

struct DayTimelineView: View {
    let day: Date?
    let style: TimelineItemStyle
    var taskStore: TaskStore

    var body: some View {
        ScrollView(.vertical) {
            HStack(spacing: .zero) {
                VStack(alignment: .trailing, spacing: .zero) {
                    ForEach(0..<24, id: \.self) { hour in
                        if hour == 0 {
                            Text("12 AM")
                                .frame(maxHeight: .infinity, alignment: .topTrailing)
                        } else if hour < 12 {
                            Text("\(hour) AM")
                                .frame(maxHeight: .infinity, alignment: .topTrailing)
                        } else if hour == 12 {
                            Text("12 PM")
                                .frame(maxHeight: .infinity, alignment: .topTrailing)
                        } else {
                            Text("\(hour - 12) PM")
                                .frame(maxHeight: .infinity, alignment: .topTrailing)
                        }
                    }
                    .bold()
                    .font(.caption)
                }
                .padding(.trailing, 6)
                .padding(.leading, 10)

                TimelineView(day: day ?? .now, taskStore: taskStore, style: style)
            }
            .padding(.top)
        }
    }
}
