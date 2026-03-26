// ConfettiView - Particle animation for task completion celebration (self-implemented)
// Source: SwiftUI animation and GeometryReader
// - https://developer.apple.com/documentation/swiftui/animation
// - https://developer.apple.com/documentation/swiftui/geometryreader
// Inspired by: https://github.com/simibac/ConfettiSwiftUI

import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let color: Color
    let size: CGFloat
    let rotation: Double
    let speed: Double
}

struct ConfettiView: View {
    @State private var pieces: [ConfettiPiece] = []
    @State private var animate = false
    let isActive: Bool

    private let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(piece.color)
                        .frame(width: piece.size, height: piece.size * 0.6)
                        .rotationEffect(.degrees(animate ? piece.rotation + 360 : piece.rotation))
                        .position(
                            x: piece.x,
                            y: animate ? geo.size.height + 50 : piece.y
                        )
                        .opacity(animate ? 0 : 1)
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    spawnConfetti(in: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
    }

    // Source: withAnimation and .easeIn for particle fall effect (self-implemented)
    // - https://developer.apple.com/documentation/swiftui/withanimation(_:_:)
    // Inspired by: https://github.com/simibac/ConfettiSwiftUI
    private func spawnConfetti(in size: CGSize) {
        pieces = (0..<40).map { _ in
            ConfettiPiece(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: -50...size.height * 0.3),
                color: colors.randomElement() ?? .blue,
                size: CGFloat.random(in: 6...12),
                rotation: Double.random(in: 0...360),
                speed: Double.random(in: 1.5...3.0)
            )
        }
        animate = false
        withAnimation(.easeIn(duration: 2.5)) {
            animate = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            pieces = []
            animate = false
        }
    }
}
