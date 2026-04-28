import SwiftUI

enum GalleryFilter: Int, CaseIterable, Identifiable {
    case all, week, favorites
    var id: Int { rawValue }
    var label: String {
        switch self {
        case .all:        return "Tümü"
        case .week:       return "Bu hafta"
        case .favorites:  return "Favoriler"
        }
    }
}

struct GalleryScreen: View {
    @EnvironmentObject var app: AppState
    @State private var filter: GalleryFilter = .all
    @State private var detailPhoto: EditedPhoto?

    private let cols = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Galeri").font(FR.Font.h2).foregroundStyle(FR.Color.ink)
                Spacer()
                FRRoundIconButton(symbol: "magnifyingglass", iconSize: 16) {}
                FRRoundIconButton(symbol: "ellipsis", iconSize: 18) {}
            }
            .padding(.horizontal, 20).padding(.bottom, 8)

            filterChips

            if app.photos.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    let visible = filteredPhotos
                    if visible.isEmpty {
                        emptyFilterMessage
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            grouped(visible)
                        }
                        .padding(.bottom, 110)
                    }
                }
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
        .fullScreenCover(item: $detailPhoto) { p in
            PhotoDetailView(photoId: p.id)
                .environmentObject(app)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(GalleryFilter.allCases) { f in
                    Button { filter = f } label: {
                        Text(label(for: f))
                            .font(FR.Font.text(13, weight: .semibold))
                            .foregroundStyle(filter == f ? .white : FR.Color.ink2)
                            .padding(.horizontal, 14).frame(height: 32)
                            .background(filter == f ? FR.Color.ink : FR.Color.surface)
                            .overlay(
                                Capsule().stroke(filter == f ? .clear : FR.Color.line, lineWidth: 1)
                            )
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
    }

    private func label(for f: GalleryFilter) -> String {
        switch f {
        case .all:        return "Tümü · \(app.photos.count)"
        case .week:       return "Bu hafta"
        case .favorites:  return "Favoriler · \(app.favoriteCount)"
        }
    }

    private var filteredPhotos: [EditedPhoto] {
        switch filter {
        case .all:        return app.photos
        case .week:       return app.thisWeekPhotos
        case .favorites:  return app.photos.filter(\.isFavorite)
        }
    }

    @ViewBuilder
    private func grouped(_ photos: [EditedPhoto]) -> some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let todayPhotos = photos.filter { cal.isDate($0.date, inSameDayAs: today) }
        let earlier = photos.filter { !cal.isDate($0.date, inSameDayAs: today) }

        if !todayPhotos.isEmpty {
            sectionLabel("Bugün")
            grid(todayPhotos)
        }
        if !earlier.isEmpty {
            sectionLabel("Bu hafta").padding(.top, 20)
            grid(earlier)
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(FR.Font.text(12, weight: .semibold))
            .foregroundStyle(FR.Color.ink3)
            .padding(.horizontal, 20).padding(.vertical, 8)
    }

    private func grid(_ photos: [EditedPhoto]) -> some View {
        LazyVGrid(columns: cols, spacing: 6) {
            ForEach(photos) { p in
                photoTile(p)
                    .onTapGesture { detailPhoto = p }
                    .onLongPressGesture(minimumDuration: 0.4) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        app.toggleFavorite(p.id)
                    }
            }
        }
        .padding(.horizontal, 20)
    }

    private func photoTile(_ p: EditedPhoto) -> some View {
        ZStack(alignment: .topLeading) {
            Group {
                if let ui = p.image {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    FR.Color.surface2
                }
            }
            .aspectRatio(1, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if p.isNew {
                Text("YENİ")
                    .font(FR.Font.text(9, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(FR.Color.flame500)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .padding(6)
            }

            if p.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
                    .padding(6)
            }
        }
    }

    // MARK: - Empty states

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(FR.Color.flame50)
                Image(systemName: "photo.stack")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(FR.Color.flame600)
            }
            .frame(width: 96, height: 96)

            VStack(spacing: 6) {
                Text("Henüz görsel yok")
                    .font(FR.Font.h3).foregroundStyle(FR.Color.ink)
                Text("Bir düzenleme oluşturduğunda burada görünür.")
                    .font(FR.Font.bodySm).foregroundStyle(FR.Color.ink3)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 40)
            Spacer()
            Spacer()
        }
    }

    private var emptyFilterMessage: some View {
        VStack(spacing: 6) {
            Image(systemName: filter == .favorites ? "heart" : "tray")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(FR.Color.ink3)
                .padding(.bottom, 6)
            Text(filter == .favorites
                 ? "Favori görselin yok"
                 : "Bu zamanda görsel yok")
                .font(FR.Font.text(14, weight: .semibold))
                .foregroundStyle(FR.Color.ink2)
            if filter == .favorites {
                Text("Bir görsele basılı tut → favorilere ekle.")
                    .font(FR.Font.text(12))
                    .foregroundStyle(FR.Color.ink3)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Photo Detail

struct PhotoDetailView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let photoId: UUID
    @State private var showDeleteConfirm = false

    private var photo: EditedPhoto? {
        app.photos.first { $0.id == photoId }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let photo, let img = photo.image {
                VStack {
                    topBar(photo: photo)
                    Spacer()
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .padding(.horizontal, 12)
                    Spacer()
                    if !photo.label.isEmpty {
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(FR.Color.flame400)
                            Text(photo.label)
                                .font(FR.Font.text(13))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(14)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            } else {
                Text("Görsel bulunamadı")
                    .foregroundStyle(.white)
            }
        }
        .preferredColorScheme(.dark)
        .alert("Görseli sil?", isPresented: $showDeleteConfirm) {
            Button("Vazgeç", role: .cancel) {}
            Button("Sil", role: .destructive) {
                app.deletePhoto(photoId)
                dismiss()
            }
        } message: {
            Text("Bu işlem geri alınamaz.")
        }
    }

    private func topBar(photo: EditedPhoto) -> some View {
        HStack {
            Button { dismiss() } label: {
                ZStack {
                    Circle().fill(.white.opacity(0.12))
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 36, height: 36)
            }
            Spacer()
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                app.toggleFavorite(photoId)
            } label: {
                ZStack {
                    Circle().fill(.white.opacity(0.12))
                    Image(systemName: photo.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(photo.isFavorite ? FR.Color.flame400 : .white)
                }
                .frame(width: 36, height: 36)
            }
            Button {
                showDeleteConfirm = true
            } label: {
                ZStack {
                    Circle().fill(.white.opacity(0.12))
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white)
                }
                .frame(width: 36, height: 36)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}
