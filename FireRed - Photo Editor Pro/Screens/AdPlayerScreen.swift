import SwiftUI

struct AdPlayerScreen: View {
    @EnvironmentObject var app: AppState
    var onComplete: () -> Void = {}
    var onClose: () -> Void = {}

    @State private var elapsedSeconds = 12

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                videoArea
                infoBar
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { startCountdown() }
    }

    private var videoArea: some View {
        ZStack {
            FRPhoto(hue: 210, sat: 40, light: 35)

            ZStack {
                Circle().fill(.white.opacity(0.18))
                Image(systemName: "play.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 64, height: 64)
            .overlay(Circle().stroke(.white.opacity(0.25), lineWidth: 1))

            VStack {
                HStack {
                    Text("SPONSORLU")
                        .font(FR.Font.text(10, weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(.black.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    Spacer()
                    HStack(spacing: 8) {
                        Text(formattedTime)
                            .font(FR.Font.mono(11, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(.black.opacity(0.5))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        Button {
                            if elapsedSeconds <= 0 { onClose() }
                        } label: {
                            Text("Atla \(max(0, elapsedSeconds))s")
                                .font(FR.Font.text(11, weight: .bold))
                                .foregroundStyle(.black)
                                .padding(.horizontal, 12).frame(height: 28)
                                .background(.white.opacity(0.95))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .opacity(elapsedSeconds > 0 ? 0.5 : 1)
                        }
                        .disabled(elapsedSeconds > 0)
                    }
                }
                .padding(.top, 60).padding(.horizontal, 16)

                Spacer()

                ZStack(alignment: .leading) {
                    Rectangle().fill(.white.opacity(0.15)).frame(height: 3)
                    GeometryReader { g in
                        Rectangle()
                            .fill(FR.Color.flame500)
                            .frame(width: g.size.width * progress, height: 3)
                    }
                    .frame(height: 3)
                }
            }
        }
    }

    private var infoBar: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(FR.Gradient.flame)
                Image(systemName: "flame.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("Reklam izle, kredi kazan")
                    .font(FR.Font.text(14, weight: .bold))
                    .foregroundStyle(.white)
                Text("3 reklam = +1 kredi · Bugün \(min(app.adsWatchedToday + 1, app.maxAdsPerDay))/\(app.maxAdsPerDay)")
                    .font(FR.Font.text(11))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            HStack(spacing: 4) {
                FireCoin(size: 20)
                Text("\((app.adsWatchedToday + 1) % app.adsPerCreditCycle == 0 ? "+1" : "")")
                    .font(FR.Font.text(16, weight: .bold))
                    .foregroundStyle(FR.Color.flame400)
            }
        }
        .padding(20)
        .padding(.bottom, 16)
        .background(FR.Color.editorBg2)
    }

    private var progress: Double {
        let total = 30.0
        let used = max(0, total - Double(elapsedSeconds + 12))
        return min(1, max(0, used / total + 0.4))
    }

    private var formattedTime: String {
        let total = 30
        let remaining = max(0, total - (30 - elapsedSeconds - 12))
        let m = remaining / 60
        let s = remaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            Task { @MainActor in
                if elapsedSeconds > 0 {
                    elapsedSeconds -= 1
                } else {
                    t.invalidate()
                    app.recordAdWatched()
                    onComplete()
                }
            }
        }
    }
}
