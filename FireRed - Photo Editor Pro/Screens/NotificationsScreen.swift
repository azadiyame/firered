import SwiftUI

struct NotificationsScreen: View {
    @EnvironmentObject var app: AppState
    var onBack: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                FRRoundIconButton(symbol: "chevron.left", iconSize: 16) { onBack() }
                Text("Bildirimler")
                    .font(FR.Font.display(17, weight: .bold))
                    .foregroundStyle(FR.Color.ink)
                Spacer()
                if app.unreadNotificationCount > 0 {
                    Button {
                        withAnimation { app.markAllNotificationsRead() }
                    } label: {
                        Text("Tümünü oku")
                            .font(FR.Font.text(13, weight: .semibold))
                            .foregroundStyle(FR.Color.flame600)
                            .padding(.horizontal, 12).frame(height: 32)
                    }
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 12)

            if app.notifications.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 8) {
                        ForEach(app.notifications) { item in
                            row(item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 40)
                }
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
    }

    private func row(_ item: AppNotification) -> some View {
        ZStack(alignment: .topTrailing) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(item.isUnread ? FR.Color.flame100 : FR.Color.surface2)
                    if item.useFireCoin {
                        FireCoin(size: 20)
                    } else if !item.symbol.isEmpty {
                        Image(systemName: item.symbol)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(FR.Color.flame600)
                    }
                }
                .frame(width: 38, height: 38)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title)
                            .font(FR.Font.text(14, weight: .bold))
                            .foregroundStyle(FR.Color.ink)
                        Spacer()
                        Text(item.timeAgo)
                            .font(FR.Font.mono(11))
                            .foregroundStyle(FR.Color.ink3)
                    }
                    Text(item.detail)
                        .font(FR.Font.text(12))
                        .foregroundStyle(FR.Color.ink2)
                }
            }
            .padding(14)
            .background(item.isUnread ? FR.Color.flame50 : FR.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(item.isUnread ? FR.Color.flame200 : FR.Color.line, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if item.isUnread {
                Circle()
                    .fill(FR.Color.flame500)
                    .frame(width: 7, height: 7)
                    .offset(x: -10, y: 18)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "bell.slash")
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(FR.Color.ink3)
            Text("Bildirim yok")
                .font(FR.Font.h3)
                .foregroundStyle(FR.Color.ink)
            Text("Yeni bir şey olduğunda burada görünür.")
                .font(FR.Font.bodySm)
                .foregroundStyle(FR.Color.ink3)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
