import SwiftUI

struct PaywallScreen: View {
    @EnvironmentObject var app: AppState
    var onClose: () -> Void = {}

    private struct Pack: Identifiable {
        let id = UUID()
        let qty: Int
        let price: String
        let per: String
        let badge: String?
        let isBest: Bool
    }

    private let packs: [Pack] = [
        .init(qty: 10, price: "$5",  per: "$0.50", badge: nil,             isBest: false),
        .init(qty: 20, price: "$7",  per: "$0.35", badge: "POPÜLER",       isBest: true),
        .init(qty: 30, price: "$15", per: "$0.50", badge: nil,             isBest: false),
        .init(qty: 50, price: "$25", per: "$0.50", badge: "EN İYİ DEĞER",  isBest: false)
    ]

    @State private var selected = 1

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                FRRoundIconButton(symbol: "xmark", iconSize: 16) { onClose() }
                Spacer()
                Button {} label: {
                    Text("Geri yükle")
                        .font(FR.Font.text(13, weight: .semibold))
                        .foregroundStyle(FR.Color.ink3)
                        .padding(.horizontal, 14).frame(height: 36)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 8)

            hero.padding(.horizontal, 24).padding(.bottom, 16)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(Array(packs.enumerated()), id: \.element.id) { idx, p in
                        packCard(p, selected: idx == selected) { selected = idx }
                    }

                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(FR.Color.flame50)
                            Image(systemName: "gift")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(FR.Color.flame600)
                        }
                        .frame(width: 36, height: 36)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Bedava krediler")
                                .font(FR.Font.text(14, weight: .bold))
                                .foregroundStyle(FR.Color.ink)
                            Text("Reklam izle veya arkadaş davet et")
                                .font(FR.Font.text(11))
                                .foregroundStyle(FR.Color.ink3)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(FR.Color.ink3)
                    }
                    .padding(14)
                    .background(FR.Color.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(FR.Color.line2, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }

            VStack(spacing: 10) {
                FRPrimaryButton(
                    title: "\(packs[selected].qty) kredi al — \(packs[selected].price)",
                    height: 56, fontSize: 17
                ) {
                    app.addCredits(packs[selected].qty)
                    onClose()
                }

                Text("Tek seferlik ödeme · Otomatik yenileme yok")
                    .font(FR.Font.text(11))
                    .foregroundStyle(FR.Color.ink3)
            }
            .padding(.horizontal, 20).padding(.bottom, 36)
        }
        .background(FR.Color.bg.ignoresSafeArea())
    }

    private var hero: some View {
        VStack(spacing: 6) {
            ZStack {
                FireCoin(size: 70)
                ZStack {
                    Circle().fill(.white)
                        .overlay(Circle().stroke(FR.Color.flame500, lineWidth: 2))
                    Text("+")
                        .font(FR.Font.display(13, weight: .bold))
                        .foregroundStyle(FR.Color.flame600)
                }
                .frame(width: 28, height: 28)
                .offset(x: 32, y: -32)
            }
            .padding(.bottom, 8)

            (Text("Kredi ").foregroundStyle(FR.Color.ink) +
             Text("satın al").foregroundStyle(FR.Color.flame500))
                .font(FR.Font.h1)
                .multilineTextAlignment(.center)

            Text("1 kredi = 1 AI işlem. Krediler süresiz, abonelik yok.")
                .font(FR.Font.bodySm)
                .foregroundStyle(FR.Color.ink2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
        }
    }

    private func packCard(_ p: Pack, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 14) {
                    ZStack {
                        FireCoin(size: 36).offset(x: -8, y: 4)
                        FireCoin(size: 36).offset(x: 2, y: -2)
                        if p.qty >= 30 { FireCoin(size: 36).offset(x: 12, y: 6) }
                    }
                    .frame(width: 52, height: 52)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text("\(p.qty) kredi")
                                .font(FR.Font.display(20, weight: .bold))
                                .foregroundStyle(FR.Color.ink)
                            if let badge = p.badge {
                                Text(badge)
                                    .font(FR.Font.text(9, weight: .bold))
                                    .tracking(0.5)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                    .background(p.isBest ? FR.Color.flame500 : FR.Color.ink)
                                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            }
                        }
                        Text("kredi başına \(p.per)")
                            .font(FR.Font.text(12))
                            .foregroundStyle(FR.Color.ink3)
                    }
                    Spacer()
                    Text(p.price)
                        .font(FR.Font.display(20, weight: .bold))
                        .foregroundStyle(FR.Color.ink)
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(selected ? FR.Color.flame50 : FR.Color.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(selected ? FR.Color.flame500 : FR.Color.line, lineWidth: selected ? 2 : 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                if selected {
                    ZStack {
                        Circle().fill(FR.Color.flame500)
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 22, height: 22)
                    .offset(x: -12, y: 12)
                }
            }
        }
        .buttonStyle(FRPressStyle())
    }
}
