import SwiftUI

struct PunishmentOverlayView: View {
    @ObservedObject var state: OverlayState
    let fingerStyle: FingerStyle

    @State private var wagglePhase = false
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(appeared ? 0.5 : 0)

            VStack(spacing: 20) {
                fingerView
                    .rotationEffect(.degrees(wagglePhase ? 18 : -18))
                    .offset(x: wagglePhase ? 14 : -14)
                    .scaleEffect(appeared ? 1.0 : 0.2)
                    .opacity(appeared ? 1 : 0)

                VStack(spacing: 8) {
                    Text("Nope.")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)

                    Text("Back to focus in \(state.countdown)...")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.7))
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) {
                appeared = true
            }
            withAnimation(
                .easeInOut(duration: 0.22).repeatForever(autoreverses: true)
            ) {
                wagglePhase = true
            }
        }
    }

    @ViewBuilder
    private var fingerView: some View {
        switch fingerStyle {
        case .glossy3D:
            ZStack {
                Text("👆")
                    .font(.system(size: 96))
                    .blur(radius: 12)
                    .opacity(0.3)
                    .offset(y: 6)

                Text("👆")
                    .font(.system(size: 96))
                    .shadow(color: .white.opacity(0.25), radius: 6, y: -3)
                    .shadow(color: .black.opacity(0.6), radius: 14, y: 8)
            }
        }
    }
}

/// Observable state for the overlay, enabling live countdown updates without view recreation
final class OverlayState: ObservableObject {
    @Published var countdown: Int

    init(countdown: Int = 3) {
        self.countdown = countdown
    }
}
