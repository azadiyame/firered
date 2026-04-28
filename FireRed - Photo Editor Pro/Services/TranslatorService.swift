import Foundation
import Combine
import SwiftUI

// Background prompt translator. Most diffusion image-edit models produce noticeably
// better results when prompted in English. We auto-translate any non-English prompt
// (Turkish in particular) before sending it to the GPU — without showing the user.
//
// Backend: Cloudflare Workers AI `@cf/meta/m2m100-1.2b` (free tier).
// If credentials are not configured, falls back to LibreTranslate, then to pass-through.
@MainActor
final class TranslatorService: ObservableObject {
    static let shared = TranslatorService()

    private let accountIdKey = "fr.cf.account_id"
    private let tokenKey     = "fr.cf.token"
    private let cacheKey     = "fr.translation_cache"

    @Published var hasCredentials: Bool = false
    private var memoryCache: [String: String] = [:]

    init() {
        memoryCache = (UserDefaults.standard.dictionary(forKey: cacheKey) as? [String: String]) ?? [:]
        hasCredentials = (accountId != nil) && (token != nil)
    }

    var accountId: String? { UserDefaults.standard.string(forKey: accountIdKey) }
    var token: String?     { UserDefaults.standard.string(forKey: tokenKey) }

    func setCredentials(accountId: String, token: String) {
        UserDefaults.standard.set(accountId, forKey: accountIdKey)
        UserDefaults.standard.set(token, forKey: tokenKey)
        hasCredentials = !accountId.isEmpty && !token.isEmpty
    }

    func clearCredentials() {
        UserDefaults.standard.removeObject(forKey: accountIdKey)
        UserDefaults.standard.removeObject(forKey: tokenKey)
        hasCredentials = false
    }

    /// Translate any non-English text to English. Returns the original text when
    /// it already looks English or when no backend succeeds.
    func toEnglish(_ raw: String) async -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }
        if looksEnglish(trimmed) { return trimmed }

        if let cached = memoryCache[trimmed] { return cached }

        if let viaCF = await viaCloudflare(trimmed) {
            cache(trimmed, viaCF)
            return viaCF
        }
        if let viaLibre = await viaLibreTranslate(trimmed) {
            cache(trimmed, viaLibre)
            return viaLibre
        }
        return trimmed
    }

    // MARK: - Backends

    private func viaCloudflare(_ text: String) async -> String? {
        guard let accountId, let token,
              !accountId.isEmpty, !token.isEmpty,
              let url = URL(string: "https://api.cloudflare.com/client/v4/accounts/\(accountId)/ai/run/@cf/meta/m2m100-1.2b")
        else { return nil }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 8
        req.httpBody = try? JSONSerialization.data(withJSONObject: [
            "text": text,
            "target_lang": "english"
        ])

        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }

        if let result = json["result"] as? [String: Any],
           let translated = result["translated_text"] as? String,
           !translated.isEmpty {
            return translated
        }
        return nil
    }

    // MyMemory translation API — free, no auth, ~1000 words/day per IP.
    // Used as a zero-config fallback when Cloudflare credentials aren't set.
    private func viaLibreTranslate(_ text: String) async -> String? {
        let sourceLang = guessSourceLanguage(text)
        guard
            let q = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let url = URL(string: "https://api.mymemory.translated.net/get?q=\(q)&langpair=\(sourceLang)|en")
        else { return nil }

        var req = URLRequest(url: url)
        req.timeoutInterval = 8

        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let response = json["responseData"] as? [String: Any],
              let translated = response["translatedText"] as? String,
              !translated.isEmpty
        else { return nil }
        return translated
    }

    private func guessSourceLanguage(_ text: String) -> String {
        let lower = text.lowercased()
        if lower.contains(where: "çğıöşü".contains) { return "tr" }
        if lower.contains(where: "äöüß".contains)   { return "de" }
        if lower.contains(where: "áéíóúñ".contains) { return "es" }
        if lower.contains(where: "àâçéèêëîïôûùü".contains) { return "fr" }
        // default to Turkish since this is the primary audience
        return "tr"
    }

    // MARK: - Heuristics & cache

    private func looksEnglish(_ text: String) -> Bool {
        let turkishOnly = "çğıöşüÇĞİÖŞÜ"
        if text.contains(where: { turkishOnly.contains($0) }) { return false }

        let letters = text.filter { $0.isLetter }
        guard letters.count > 2 else { return true }
        let asciiLetters = letters.filter { $0.isASCII }.count
        return Double(asciiLetters) / Double(letters.count) > 0.95
    }

    private func cache(_ raw: String, _ translated: String) {
        memoryCache[raw] = translated
        // keep cache from growing unbounded
        if memoryCache.count > 200 {
            memoryCache.removeAll()
        }
        UserDefaults.standard.set(memoryCache, forKey: cacheKey)
    }
}
