import SwiftUI

struct RewardsScreen: View {
    @EnvironmentObject var app: AppState
    var onBack: () -> Void = {}
    var onWatchAd: () -> Void = {}
    var onBuyCredits: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                FRRoundIconButton(symbol: "chevron.left", iconSize: 16) { onBack() }
                Text("Ücretsiz Krediler")
                    .font(FR.Font.display(17, weight: .bold))
                    .foregroundStyle(FR.Color.ink)
                Spacer()
                FRCreditPill(credits: app.credits, showPlus: false)
            }
            .padding(.horizontal, 20).padding(.bottom, 12)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    adRewardCard
                    explainerCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
    }

    private var adRewardCard: some View {
        let watched = app.adsWatchedToday
        let remaining = app.adsRemainingToday
        let cycle = app.adsPerCreditCycle
        let progress = Double(watched % cycle) / Double(cycle)
        let dailyDone = remaining == 0

        return ZStack {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.white.opacity(0.22))
                        Image(systemName: "play.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 56, height: 56)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reklam izle, kredi kazan")
                            .font(FR.Font.display(16, weight: .bold))
                            .foregroundStyle(.white)
                        Text("\(cycle) reklam = +1 kredi · Bugün \(watched)/\(app.maxAdsPerDay)")
                            .font(FR.Font.text(12))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer(minLength: 0)
                }

                // progress bar toward next credit
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.22)).frame(height: 6)
                    GeometryReader { g in
                        Capsule()
                            .fill(.white)
                            .frame(width: g.size.width * progress, height: 6)
                    }
                    .frame(height: 6)
                }

                Button {
                    if dailyDone {
                        onBuyCredits()
                    } else {
                        onWatchAd()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: dailyDone ? "cart.fill" : "play.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text(dailyDone
                             ? "Bugünlük doldu — Kredi satın al"
                             : "İzle ve kazan (\(remaining) hak kaldı)")
                            .font(FR.Font.display(14, weight: .bold))
                    }
                    .foregroundStyle(FR.Color.flame700)
                    .frame(maxWidth: .infinity).frame(height: 44)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(FRPressStyle())
            }
            .padding(18)
        }
        .background(FR.Gradient.flame)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .frFlameShadow()
    }

    private var explainerCard: some View {
        FRCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(FR.Color.flame600)
                    Text("Nasıl çalışır?")
                        .font(FR.Font.text(14, weight: .bold))
                        .foregroundStyle(FR.Color.ink)
                }
                bullet("Her gün en fazla \(app.maxAdsPerDay) reklam izleyebilirsin.")
                bullet("\(app.adsPerCreditCycle) reklam tamamlandığında hesabına 1 kredi eklenir.")
                bullet("Daha fazla kredi için Pro paketi satın alabilirsin.")
            }
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Circle().fill(FR.Color.flame500).frame(width: 5, height: 5)
                .padding(.top, 6)
            Text(text)
                .font(FR.Font.text(13))
                .foregroundStyle(FR.Color.ink2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
