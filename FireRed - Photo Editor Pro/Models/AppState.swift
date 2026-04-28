import SwiftUI
import Combine
import UIKit

enum AppRoute: Hashable {
    case onboarding
    case login
    case main
}

enum MainTab: Hashable {
    case home, gallery, create, rewards, profile
}

struct EditedPhoto: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var imageData: Data?
    var photoLibraryIdentifier: String?
    var label: String = "Düzenleme"
    var isFavorite: Bool = false
    var isNew: Bool = false
    var date: Date = .now

    var image: UIImage? {
        guard let imageData else { return nil }
        return UIImage(data: imageData)
    }
}

struct PersistedAppState: Codable {
    var credits: Int
    var streakDay: Int
    var adsWatchedToday: Int
    var adCounterDate: Date
    var isGuest: Bool
    var userName: String
    var userFullName: String
    var userEmail: String
    var userInitial: String
    var authProvider: String
    var photos: [EditedPhoto]
    var notifications: [AppNotification]
}

extension AppNotification: Codable {}

struct AppNotification: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var detail: String
    var timeAgo: String
    var symbol: String
    var useFireCoin: Bool = false
    var isUnread: Bool = true
    var date: Date = .now
}

/// Result of attempting to watch an ad.
enum AdWatchResult {
    case watched(creditAwarded: Bool)
    case dailyLimitReached
}

@MainActor
final class AppState: ObservableObject {
    @Published var route: AppRoute = .onboarding
    @Published var selectedTab: MainTab = .home

    @Published var credits: Int = 2
    @Published var streakDay: Int = 4

    @Published var isGuest: Bool = false
    @Published var userName: String = ""
    @Published var userFullName: String = ""
    @Published var userEmail: String = ""
    @Published var userInitial: String = ""
    @Published var authProvider: String = ""

    @Published var adsWatchedToday: Int = 0
    let adsPerCreditCycle: Int = 3
    let maxAdsPerDay: Int = 3
    private var adCounterDate: Date = Calendar.current.startOfDay(for: .now)

    private var saveDebounceTask: Task<Void, Never>?

    @Published var photos: [EditedPhoto] = []
    @Published var notifications: [AppNotification] = []

    init() {
        if let saved = PersistenceService.shared.load() {
            // Returning user — restore everything and skip onboarding/login.
            credits = saved.credits
            streakDay = saved.streakDay
            adsWatchedToday = saved.adsWatchedToday
            adCounterDate = saved.adCounterDate
            isGuest = saved.isGuest
            userName = saved.userName
            userFullName = saved.userFullName
            userEmail = saved.userEmail
            userInitial = saved.userInitial
            authProvider = saved.authProvider
            photos = saved.photos
            notifications = saved.notifications
            route = .main
        } else {
            // First launch — seed welcome notifications.
            notifications = [
                AppNotification(
                    title: "FireRed'e hoş geldin! 🔥",
                    detail: "2 ücretsiz kredi hesabına eklendi.",
                    timeAgo: "Şimdi",
                    symbol: "flame.fill",
                    isUnread: true
                ),
                AppNotification(
                    title: "İlk düzenlemeni yap",
                    detail: "AI araçlarıyla fotoğraflarına hayat ver.",
                    timeAgo: "Şimdi",
                    symbol: "sparkles",
                    isUnread: true
                )
            ]
        }
    }

    private func scheduleSave() {
        saveDebounceTask?.cancel()
        saveDebounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 400_000_000)
            await self?.persistNow()
        }
    }

    private func persistNow() {
        let snapshot = PersistedAppState(
            credits: credits,
            streakDay: streakDay,
            adsWatchedToday: adsWatchedToday,
            adCounterDate: adCounterDate,
            isGuest: isGuest,
            userName: userName,
            userFullName: userFullName,
            userEmail: userEmail,
            userInitial: userInitial,
            authProvider: authProvider,
            photos: photos,
            notifications: notifications
        )
        PersistenceService.shared.save(snapshot)
    }

    var totalEdits: Int { photos.count }
    var favoriteCount: Int { photos.filter(\.isFavorite).count }
    var thisWeekPhotos: [EditedPhoto] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        return photos.filter { $0.date >= cutoff }
    }
    var unreadNotificationCount: Int { notifications.filter(\.isUnread).count }

    var greetingTitle: String {
        isGuest ? "Hoş geldin 👋" : "Merhaba, \(userName) 👋"
    }
    var displayName: String { isGuest ? "Misafir Kullanıcı" : userFullName }
    var displaySubtitle: String { isGuest ? "Hesap oluştur ve verilerini koru" : userEmail }

    // MARK: - Photos

    func saveEdit(_ image: UIImage, label: String = "Düzenleme", photoLibraryId: String? = nil) {
        let data = image.pngData() ?? image.jpegData(compressionQuality: 0.92)
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeLabel = trimmedLabel.isEmpty ? "Düzenleme" : String(trimmedLabel.prefix(40))

        photos = photos.map { var p = $0; p.isNew = false; return p }
        photos.insert(
            EditedPhoto(
                imageData: data,
                photoLibraryIdentifier: photoLibraryId,
                label: safeLabel,
                isFavorite: false,
                isNew: true,
                date: .now
            ),
            at: 0
        )

        notifications.insert(AppNotification(
            title: "Düzenleme tamamlandı",
            detail: photoLibraryId != nil
                ? "\"\(safeLabel)\" Fotoğraflar uygulamasına da kaydedildi."
                : "\"\(safeLabel)\" galeriye eklendi.",
            timeAgo: "Şimdi",
            symbol: "checkmark.circle.fill",
            isUnread: true
        ), at: 0)
        scheduleSave()
    }

    func toggleFavorite(_ id: UUID) {
        guard let i = photos.firstIndex(where: { $0.id == id }) else { return }
        photos[i].isFavorite.toggle()
        scheduleSave()
    }

    func deletePhoto(_ id: UUID) {
        photos.removeAll { $0.id == id }
        scheduleSave()
    }

    // MARK: - Credits & Ads

    @discardableResult
    func consumeCredit(_ amount: Int = 1) -> Bool {
        guard credits >= amount else { return false }
        credits -= amount
        scheduleSave()
        return true
    }

    func addCredits(_ amount: Int) {
        credits += amount
        scheduleSave()
    }

    /// Reset the per-day ad counter when the day rolls over.
    func resetAdCounterIfNewDay() {
        let today = Calendar.current.startOfDay(for: .now)
        if today > adCounterDate {
            adCounterDate = today
            adsWatchedToday = 0
        }
    }

    var adsRemainingToday: Int {
        resetAdCounterIfNewDay()
        return max(0, maxAdsPerDay - adsWatchedToday)
    }

    var canWatchAd: Bool { adsRemainingToday > 0 }

    /// Record one ad view. If it completes a cycle (every 3 watches), award 1 credit.
    @discardableResult
    func recordAdWatched() -> AdWatchResult {
        resetAdCounterIfNewDay()
        guard adsWatchedToday < maxAdsPerDay else { return .dailyLimitReached }
        adsWatchedToday += 1
        let earnedCredit = (adsWatchedToday % adsPerCreditCycle == 0)
        if earnedCredit {
            credits += 1
            notifications.insert(AppNotification(
                title: "+1 kredi kazandın! 🔥",
                detail: "3 reklam izleme ödülü hesabına eklendi.",
                timeAgo: "Şimdi",
                symbol: "",
                useFireCoin: true,
                isUnread: true
            ), at: 0)
        }
        scheduleSave()
        return .watched(creditAwarded: earnedCredit)
    }

    // MARK: - Notifications

    func markAllNotificationsRead() {
        for i in notifications.indices {
            notifications[i].isUnread = false
        }
        scheduleSave()
    }

    // MARK: - Auth

    func signInAsGuest() {
        isGuest = true
        userName = "Misafir"
        userFullName = "Misafir Kullanıcı"
        userEmail = ""
        userInitial = "M"
        authProvider = ""
        route = .main
        scheduleSave()
    }

    func startOnboarding() { route = .login }

    func signOut() {
        route = .login
        scheduleSave()
    }
}
