import SwiftUI

struct OnboardingScreen: View {
    @EnvironmentObject var app: AppState

    private struct ToolPill: Identifiable {
        let id = UUID()
        let symbol: String
        let title: String
    }

    private let tools: [ToolPill] = [
        .init(symbol: "square.dashed",            title: "Arka Plan Sil"),
        .init(symbol: "arrow.up.left.and.arrow.down.right", title: "AI Büyütme"),
        .init(symbol: "person.crop.circle",       title: "Portre Rötuş"),
        .init(symbol: "paintpalette",             title: "Renklendir"),
        .init(symbol: "eraser",                   title: "Obje Sil"),
        .init(symbol: "wand.and.stars",           title: "Stil Transferi")
    ]

    var body: some View {
        ZStack {
            FR.Color.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                hero
                    .padding(.top, 40)

                Spacer(minLength: 16)

                bottomCTA
            }
        }
    }

    private var hero: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(
                    RadialGradient(colors: [FR.Color.flame400.opacity(0.55), .clear],
                                   center: .init(x: 0.3, y: 0.3),
                                   startRadius: 30, endRadius: 220)
                )
                .frame(width: 360, height: 360)
                .offset(x: 80, y: -80)
                .blur(radius: 8)

            Circle()
                .fill(RadialGradient(colors: [FR.Color.flame200.opacity(0.6), .clear],
                                     center: .init(x: 0.6, y: 0.4),
                                     startRadius: 20, endRadius: 160))
                .frame(width: 280, height: 280)
                .offset(x: -100, y: 260)

            VStack(alignment: .leading, spacing: 0) {
                FRLogo(size: 36, iconSize: 20, fontSize: 18)
                    .padding(.horizontal, 28)
                    .padding(.top, 40)

                photoPreview
                    .padding(.top, 36)
                    .padding(.horizontal, 28)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(tools) { tool in
                        HStack(spacing: 10) {
                            Image(systemName: tool.symbol)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(FR.Color.flame500)
                                .frame(width: 22)
                            Text(tool.title)
                                .font(FR.Font.text(13, weight: .semibold))
                                .foregroundStyle(FR.Color.ink)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(FR.Color.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(FR.Color.line, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 50)
            }
        }
        .clipped()
    }

    private var photoPreview: some View {
        // Width-bounded host so the parent VStack never grows wider than the screen.
        // (scaledToFill() on a bare Image lets the natural image size leak out.)
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(FR.Color.surface2)
                .frame(maxWidth: .infinity)
                .frame(height: 230)
                .overlay {
                    Image("HeroBeforeAfter")
                        .resizable()
                        .scaledToFill()
                }
                .overlay {
                    Circle().fill(.white)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "arrow.left.and.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(FR.Color.ink)
                        )
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 4)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .frPopShadow()

            HStack(spacing: 10) {
                FireCoin(size: 24)
                VStack(alignment: .leading, spacing: 1) {
                    Text("HEDİYE")
                        .font(FR.Font.text(10, weight: .semibold))
                        .tracking(0.4)
                        .foregroundStyle(FR.Color.ink3)
                    Text("2 ücretsiz kredi")
                        .font(FR.Font.display(13, weight: .bold))
                        .foregroundStyle(FR.Color.ink)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(FR.Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(FR.Color.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .frPopShadow()
            .padding(.trailing, 10)
            .padding(.bottom, -14)
        }
        .padding(.bottom, 14)
    }

    private var bottomCTA: some View {
        VStack(spacing: 14) {
            VStack(spacing: 8) {
                (Text("Fotoğraflarına ").foregroundStyle(FR.Color.ink) +
                 Text("ateş").foregroundStyle(FR.Color.flame500) +
                 Text(" ver.").foregroundStyle(FR.Color.ink))
                    .font(FR.Font.h2)
                    .multilineTextAlignment(.center)

                Text("AI ile saniyeler içinde profesyonel sonuçlar.")
                    .font(FR.Font.bodySm)
                    .foregroundStyle(FR.Color.ink2)
            }
            .padding(.horizontal, 12)

            FRPrimaryButton(title: "Başlayalım") {
                app.startOnboarding()
            }
            .padding(.horizontal, 24)

            HStack(spacing: 6) {
                ForEach(0..<3) { i in
                    Capsule()
                        .fill(i == 0 ? FR.Color.flame500 : FR.Color.line2)
                        .frame(width: i == 0 ? 18 : 6, height: 6)
                }
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 36)
    }
}
