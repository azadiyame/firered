import SwiftUI

struct AITool: Identifiable {
    let id = UUID()
    let symbol: String
    let title: String
    let detail: String
    let cost: Int
    let isHot: Bool
    let operation: AIOperation?
}

let homeTools: [AITool] = [
    .init(symbol: "square.dashed",                       title: "Arka Plan Sil",  detail: "Tek tıkla",       cost: 1, isHot: false, operation: .removeBackground),
    .init(symbol: "arrow.up.left.and.arrow.down.right",  title: "AI Büyütme",     detail: "4× HD",           cost: 1, isHot: true,  operation: .upscale),
    .init(symbol: "person.crop.circle",                  title: "Portre Rötuş",   detail: "Yüz iyileştir",   cost: 1, isHot: false, operation: .portraitRetouch),
    .init(symbol: "paintpalette",                        title: "Renklendir",     detail: "B&W → renk",      cost: 1, isHot: false, operation: .colorize),
    .init(symbol: "eraser",                              title: "Obje Sil",       detail: "AI inpaint",      cost: 1, isHot: false, operation: .removeObject),
    .init(symbol: "wand.and.stars",                      title: "Stil Transfer",  detail: "40+ stil",        cost: 1, isHot: false, operation: .styleTransfer),
    .init(symbol: "camera.filters",                      title: "Filtreler",      detail: "Bedava",          cost: 0, isHot: false, operation: nil),
    .init(symbol: "slider.horizontal.3",                 title: "Manuel Düzenle", detail: "Bedava",          cost: 0, isHot: false, operation: nil)
]

struct HomeScreen: View {
    @EnvironmentObject var app: AppState
    var onToolTap: (AITool) -> Void = { _ in }
    var onOpenRewards: () -> Void = {}
    var onOpenPaywall: () -> Void = {}
    var onOpenNotifications: () -> Void = {}
    var onOpenGallery: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            header
            heading

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    beforeAfterBanner
                        .padding(.horizontal, 20)
                        .padding(.bottom, 14)
                    rewardBanner.padding(.horizontal, 20).padding(.bottom, 18)

                    HStack(alignment: .firstTextBaseline) {
                        Text("AI Araçları").font(FR.Font.h3).foregroundStyle(FR.Color.ink)
                        Spacer()
                        Text("1 kredi = 1 işlem")
                            .font(FR.Font.text(12, weight: .semibold))
                            .foregroundStyle(FR.Color.ink3)
                    }
                    .padding(.horizontal, 20).padding(.bottom, 12)

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ], spacing: 10) {
                        ForEach(homeTools) { tool in
                            toolCard(tool)
                                .onTapGesture { onToolTap(tool) }
                        }
                    }
                    .padding(.horizontal, 20)

                    if !app.photos.isEmpty {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Son Düzenlemelerim").font(FR.Font.h3).foregroundStyle(FR.Color.ink)
                            Spacer()
                            Button { onOpenGallery() } label: {
                                Text("Tümü →")
                                    .font(FR.Font.text(12, weight: .semibold))
                                    .foregroundStyle(FR.Color.flame600)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 12)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(app.photos.prefix(6)) { photo in
                                    Group {
                                        if let img = photo.image {
                                            Image(uiImage: img)
                                                .resizable()
                                                .scaledToFill()
                                        } else {
                                            FR.Color.surface2
                                        }
                                    }
                                    .frame(width: 120, height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(FR.Color.line, lineWidth: 1)
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    Color.clear.frame(height: 110)
                }
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            FRLogo()
            Spacer()
            FRRoundIconButton(symbol: "bell", dot: app.unreadNotificationCount > 0) {
                onOpenNotifications()
            }
            FRCreditPill(credits: app.credits) {
                onOpenPaywall()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(app.greetingTitle)
                .font(FR.Font.text(13, weight: .semibold))
                .foregroundStyle(FR.Color.ink3)
            Text("Ne düzenlemek\nistersin?")
                .font(FR.Font.h1)
                .foregroundStyle(FR.Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    private var beforeAfterBanner: some View {
        ZStack(alignment: .bottomLeading) {
            Image("HeroBeforeAfter")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .clipped()

            // bottom-up gradient so the caption stays readable on any image
            LinearGradient(
                colors: [.clear, .black.opacity(0.55)],
                startPoint: .top, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12, weight: .bold))
                    Text("AI MUCİZESİ")
                        .font(FR.Font.text(11, weight: .bold))
                        .tracking(0.6)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(.ultraThinMaterial.opacity(0.6))
                .background(FR.Color.flame500.opacity(0.85))
                .clipShape(Capsule())

                Text("Karakalemi gerçek\nfotoğrafa dönüştür")
                    .font(FR.Font.display(20, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
            }
            .padding(16)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(FR.Color.line, lineWidth: 1)
        )
        .frPopShadow()
    }

    private var rewardBanner: some View {
        Button(action: onOpenRewards) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 130))
                    .foregroundStyle(.white.opacity(0.18))
                    .offset(x: 30, y: -20)

                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(.white.opacity(0.22))
                        Image(systemName: "play.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 48, height: 48)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("ÜCRETSİZ")
                            .font(FR.Font.text(12, weight: .semibold))
                            .tracking(0.5)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("3 reklam izle, +1 kredi kazan")
                            .font(FR.Font.display(17, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(18)
            }
            .background(FR.Gradient.flame)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .frFlameShadow()
        }
        .buttonStyle(FRPressStyle())
    }

    private func toolCard(_ tool: AITool) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(FR.Color.flame50)
                    Image(systemName: tool.symbol)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(FR.Color.flame600)
                }
                .frame(width: 44, height: 44)

                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 2) {
                    Text(tool.title)
                        .font(FR.Font.display(14, weight: .bold))
                        .foregroundStyle(FR.Color.ink)

                    HStack {
                        Text(tool.detail)
                            .font(FR.Font.text(11))
                            .foregroundStyle(FR.Color.ink3)
                        Spacer(minLength: 0)
                        if tool.cost > 0 {
                            HStack(spacing: 3) {
                                FireCoin(size: 12)
                                Text("\(tool.cost)")
                                    .font(FR.Font.text(11, weight: .bold))
                                    .foregroundStyle(FR.Color.flame600)
                            }
                        } else {
                            Text("FREE")
                                .font(FR.Font.text(10, weight: .bold))
                                .foregroundStyle(FR.Color.success)
                        }
                    }
                }
            }
            .padding(14)
            .frame(minHeight: 120, alignment: .topLeading)
            .background(FR.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(FR.Color.line, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            if tool.isHot {
                Text("YENİ")
                    .font(FR.Font.text(9, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(FR.Color.flame500)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .offset(x: -10, y: 10)
            }
        }
    }
}
