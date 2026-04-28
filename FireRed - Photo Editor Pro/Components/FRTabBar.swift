import SwiftUI

struct FRTabBar: View {
    @Binding var active: MainTab
    var onCreate: () -> Void = {}

    private struct TabSpec {
        let id: MainTab
        let symbol: String
        let title: String
    }

    private let tabs: [TabSpec] = [
        .init(id: .home,    symbol: "house",        title: "Ana"),
        .init(id: .gallery, symbol: "folder",       title: "Galeri"),
        .init(id: .rewards, symbol: "gift",         title: "Ödüller"),
        .init(id: .profile, symbol: "person",       title: "Profil")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.prefix(2), id: \.id) { spec in tabItem(spec) }

            Button(action: onCreate) {
                ZStack {
                    Circle().fill(FR.Gradient.flame)
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 52, height: 52)
                .frFlameShadow()
            }
            .buttonStyle(FRPressStyle())
            .frame(maxWidth: .infinity)
            .offset(y: -16)

            ForEach(tabs.suffix(2), id: \.id) { spec in tabItem(spec) }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 28)
        .background(
            ZStack {
                FR.Color.surface.opacity(0.92)
                Rectangle().fill(.ultraThinMaterial)
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle().fill(FR.Color.line).frame(height: 1)
        }
    }

    @ViewBuilder
    private func tabItem(_ spec: TabSpec) -> some View {
        let isActive = active == spec.id
        Button {
            active = spec.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: spec.symbol)
                    .font(.system(size: 22, weight: .medium))
                Text(spec.title).font(FR.Font.text(10, weight: .semibold))
            }
            .foregroundStyle(isActive ? FR.Color.flame600 : FR.Color.ink3)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(FRPressStyle())
    }
}
