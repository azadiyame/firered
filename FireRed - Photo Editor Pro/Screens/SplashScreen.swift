import SwiftUI

struct SplashScreen: View {
    @State private var animateIn = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            FR.Color.bg.ignoresSafeArea()

            // soft warm radial glow behind the logo
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            FR.Color.flame400.opacity(0.45),
                            FR.Color.flame500.opacity(0)
                        ],
                        center: .center,
                        startRadius: 20, endRadius: 240
                    )
                )
                .frame(width: 480, height: 480)
                .scaleEffect(pulse ? 1.05 : 0.95)
                .opacity(animateIn ? 1 : 0)

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(FR.Gradient.flame)
                Image(systemName: "flame.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 104, height: 104)
            .frFlameShadow()
            .scaleEffect(animateIn ? 1 : 0.7)
            .opacity(animateIn ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) {
                animateIn = true
            }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

#Preview { SplashScreen() }
