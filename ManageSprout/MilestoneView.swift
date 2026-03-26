// MilestoneView - Celebration popup shown when user hits a 25-point milestone (self-implemented)
// Source: SwiftUI view composition and @Environment(\.dismiss)
// - https://developer.apple.com/documentation/swiftui/environmentvalues/dismiss

import SwiftUI

struct MilestoneView: View {
    let incentive: Incentive
    let points: Int
    // Source: @Environment(\.dismiss) for programmatic sheet dismissal (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/environmentvalues/dismiss
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Text(incentive.emoji)
                .font(.system(size: 80))

            Text("You earned a reward!")
                .font(.title2.bold())

            Text("You hit \(points) points!")
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Text("Treat yourself to:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(incentive.emoji) \(incentive.name)")
                    .font(.title3.bold())
                    .foregroundStyle(.green)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal, 32)

            Spacer()

            Button {
                dismiss()
            } label: {
                Text("Awesome!")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .foregroundStyle(.white)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
    }
}
