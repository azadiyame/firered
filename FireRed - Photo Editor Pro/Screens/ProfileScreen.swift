import SwiftUI

struct ProfileScreen: View {
    @EnvironmentObject var app: AppState
    var onOpenSettings: () -> Void = {}
    var onOpenPaywall: () -> Void = {}
    var onOpenRewards: () -> Void = {}
    var onOpenGallery: () -> Void = {}
    var onOpenNotifications: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Profil").font(FR.Font.h2).foregroundStyle(FR.Color.ink)
                Spacer()
                FRRoundIconButton(symbol: "gearshape", iconSize: 18) { onOpenSettings() }
            }
            .padding(.horizontal, 20).padding(.bottom, 8)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    identityCard
                    statsRow
                    membershipCard
                    accountList
                    supportList
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 110)
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
    }

    private var identityCard: some View {
        FRCard {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(
                        app.isGuest
                        ? LinearGradient(colors: [FR.Color.ink3, FR.Color.ink2],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [Color(red: 1, green: 0.7, blue: 0.247),
                                                  Color(red: 0.91, green: 0.243, blue: 0.039)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    Text(app.userInitial)
                        .font(FR.Font.display(26, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 2) {
                    Text(app.displayName)
                        .font(FR.Font.display(17, weight: .bold))
                        .foregroundStyle(FR.Color.ink)
                    Text(app.displaySubtitle)
                        .font(FR.Font.text(12))
                        .foregroundStyle(FR.Color.ink3)
                        .lineLimit(2)
                    if !app.isGuest {
                        HStack(spacing: 5) {
                            Image(systemName: app.authProvider == "Apple" ? "apple.logo" :
                                              app.authProvider == "Google" ? "g.circle.fill" : "envelope.fill")
                                .font(.system(size: 10))
                            Text("\(app.authProvider.uppercased()) İLE")
                                .tracking(0.4)
                                .font(FR.Font.text(10, weight: .bold))
                        }
                        .foregroundStyle(FR.Color.flame700)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(FR.Color.flame50)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .padding(.top, 4)
                    } else {
                        Text("MİSAFİR")
                            .tracking(0.4)
                            .font(FR.Font.text(10, weight: .bold))
                            .foregroundStyle(FR.Color.ink2)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(FR.Color.surface2)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(.top, 4)
                    }
                }
                Spacer(minLength: 0)
                if app.isGuest {
                    Button {
                        app.signOut()
                    } label: {
                        Text("Giriş yap")
                            .font(FR.Font.text(12, weight: .bold))
                            .foregroundStyle(FR.Color.flame700)
                            .padding(.horizontal, 10).frame(height: 32)
                            .background(FR.Color.flame50)
                            .clipShape(Capsule())
                    }
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(FR.Color.bg)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(FR.Color.ink2)
                    }
                    .frame(width: 32, height: 32)
                }
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 8) {
            statCard("\(app.credits)", label: "Krediler", accent: true)
            statCard("\(app.totalEdits)", label: "Düzenleme", accent: false)
            statCard("\(app.streakDay)", label: "Gün serisi", accent: false)
        }
    }

    private func statCard(_ value: String, label: String, accent: Bool) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                if accent { FireCoin(size: 18) }
                Text(value)
                    .font(FR.Font.display(22, weight: .bold))
                    .foregroundStyle(accent ? FR.Color.flame700 : FR.Color.ink)
            }
            Text(label)
                .font(FR.Font.text(11, weight: .semibold))
                .foregroundStyle(FR.Color.ink3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(FR.Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(FR.Color.line, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var membershipCard: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("FREE ÜYELİK")
                            .font(FR.Font.text(11, weight: .bold))
                            .tracking(0.6)
                            .foregroundStyle(.white.opacity(0.9))
                        Text("Pro'ya geç, sınırsızlaştır")
                            .font(FR.Font.display(20, weight: .bold))
                            .foregroundStyle(.white)
                        Text("Reklamsız · Sınırsız kredi · 4K export")
                            .font(FR.Font.text(12))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer()
                    Image(systemName: "lock")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.white)
                }

                Button(action: onOpenPaywall) {
                    Text("Pro'ya yükselt")
                        .font(FR.Font.display(13, weight: .bold))
                        .foregroundStyle(FR.Color.flame700)
                        .padding(.horizontal, 18).frame(height: 40)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .padding(.top, 14)
            }
            .padding(18)
        }
        .background(FR.Gradient.flame)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .frFlameShadow()
    }

    private var accountList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("HESAP")
                .font(FR.Font.text(11, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(FR.Color.ink3)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                accountRow(symbol: "circle.hexagongrid.fill", title: "Kredilerim", detail: "\(app.credits) kredi", action: onOpenPaywall)
                divider()
                accountRow(symbol: "gift", title: "Ücretsiz krediler", detail: "Yeni", action: onOpenRewards)
                divider()
                accountRow(symbol: "folder", title: "Kayıtlı görseller", detail: "\(app.totalEdits)", action: onOpenGallery)
                divider()
                accountRow(symbol: "bell", title: "Bildirimler", detail: nil, action: onOpenNotifications)
            }
            .background(FR.Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FR.Color.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var supportList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DESTEK")
                .font(FR.Font.text(11, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(FR.Color.ink3)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                supportRow("Yardım Merkezi", isLast: false)
                supportRow("Geri bildirim", isLast: false)
                supportRow("Bizi değerlendir", isLast: false)
                supportRow(
                    app.isGuest ? "Giriş ekranına dön" : "Çıkış yap",
                    isLast: true,
                    danger: !app.isGuest
                ) { app.signOut() }
            }
            .background(FR.Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FR.Color.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func accountRow(symbol: String, title: String, detail: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(FR.Color.flame50)
                    Image(systemName: symbol)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FR.Color.flame600)
                }
                .frame(width: 32, height: 32)

                Text(title)
                    .font(FR.Font.text(14, weight: .semibold))
                    .foregroundStyle(FR.Color.ink)
                Spacer()
                if let detail {
                    Text(detail)
                        .font(FR.Font.text(12))
                        .foregroundStyle(FR.Color.ink3)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(FR.Color.ink4)
            }
            .padding(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func supportRow(_ title: String, isLast: Bool, danger: Bool = false, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(FR.Font.text(14, weight: .semibold))
                    .foregroundStyle(danger ? FR.Color.error : FR.Color.ink)
                Spacer()
                if !danger {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(FR.Color.ink4)
                }
            }
            .padding(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            if !isLast { divider() }
        }
    }

    private func divider() -> some View {
        Rectangle().fill(FR.Color.line).frame(height: 1)
    }
}
