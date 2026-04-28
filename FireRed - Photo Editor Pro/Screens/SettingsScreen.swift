import SwiftUI

struct SettingsScreen: View {
    var onBack: () -> Void = {}

    @State private var watermark = false
    @State private var pushNotifications = true
    @State private var streakReminder = true
    @State private var promo = false
    @State private var personalAds = true

    @State private var showAITranslateSheet = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                FRRoundIconButton(symbol: "chevron.left", iconSize: 16) { onBack() }
                Text("Ayarlar")
                    .font(FR.Font.display(17, weight: .bold))
                    .foregroundStyle(FR.Color.ink)
                Spacer()
            }
            .padding(.horizontal, 20).padding(.bottom, 12)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    section("GENEL") {
                        valueRow("Dil", value: "Türkçe")
                        divider()
                        valueRow("Görünüm", value: "Otomatik")
                        divider()
                        valueRow("Kaydetme kalitesi", value: "Yüksek")
                        divider()
                        toggleRow("Otomatik filigran", isOn: $watermark)
                    }
                    section("BİLDİRİMLER") {
                        toggleRow("Push bildirimleri", isOn: $pushNotifications)
                        divider()
                        toggleRow("Günlük seri hatırlatması", isOn: $streakReminder)
                        divider()
                        toggleRow("Promosyon ve kampanya", isOn: $promo)
                    }
                    section("GİZLİLİK") {
                        toggleRow("Kişiselleştirilmiş reklamlar", isOn: $personalAds)
                        divider()
                        valueRow("Verilerimi indir", value: "")
                        divider()
                        dangerRow("Hesabı sil")
                    }

                    section("GELİŞMİŞ") {
                        Button { showAITranslateSheet = true } label: {
                            HStack {
                                Text("AI prompt çevirisi")
                                    .font(FR.Font.text(14, weight: .semibold))
                                    .foregroundStyle(FR.Color.ink)
                                Spacer()
                                Text(TranslatorService.shared.hasCredentials ? "Açık" : "Otomatik")
                                    .font(FR.Font.text(12))
                                    .foregroundStyle(FR.Color.ink3)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(FR.Color.ink4)
                                    .padding(.leading, 8)
                            }
                            .padding(14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    Text("FireRed v1.0.0 (Build 124)")
                        .font(FR.Font.text(11))
                        .foregroundStyle(FR.Color.ink3)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
        .sheet(isPresented: $showAITranslateSheet) {
            AITranslateSettingsSheet()
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(FR.Font.text(11, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(FR.Color.ink3)
                .padding(.horizontal, 4)
            VStack(spacing: 0) { content() }
                .background(FR.Color.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(FR.Color.line, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func valueRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(FR.Font.text(14, weight: .semibold))
                .foregroundStyle(FR.Color.ink)
            Spacer()
            if !value.isEmpty {
                Text(value)
                    .font(FR.Font.text(12))
                    .foregroundStyle(FR.Color.ink3)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(FR.Color.ink4)
                .padding(.leading, 8)
        }
        .padding(14)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
                .font(FR.Font.text(14, weight: .semibold))
                .foregroundStyle(FR.Color.ink)
            Spacer()
            FRSwitch(isOn: isOn)
        }
        .padding(14)
    }

    private func dangerRow(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(FR.Font.text(14, weight: .semibold))
                .foregroundStyle(FR.Color.error)
            Spacer()
        }
        .padding(14)
    }

    private func divider() -> some View {
        Rectangle().fill(FR.Color.line).frame(height: 1)
    }
}

struct AITranslateSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var translator = TranslatorService.shared

    @State private var accountId: String = ""
    @State private var token: String = ""
    @State private var testStatus: String? = nil
    @State private var testing = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("İptal") { dismiss() }
                    .foregroundStyle(FR.Color.ink2)
                Spacer()
                Text("AI prompt çevirisi")
                    .font(FR.Font.display(17, weight: .bold))
                Spacer()
                Button("Kaydet") {
                    translator.setCredentials(accountId: accountId, token: token)
                    dismiss()
                }
                .foregroundStyle(FR.Color.flame600)
                .fontWeight(.semibold)
                .disabled(accountId.isEmpty || token.isEmpty)
            }
            .padding()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    FRCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "globe").foregroundStyle(FR.Color.flame600)
                                Text("Nasıl çalışır?").font(FR.Font.text(14, weight: .bold))
                            }
                            Text("Prompt'unuz hangi dilde olursa olsun, GPU'ya gönderilmeden önce sessizce İngilizce'ye çevrilir. Görsel modeller İngilizce'de daha iyi sonuç verir.")
                                .font(FR.Font.text(13))
                                .foregroundStyle(FR.Color.ink2)
                            Text("Cloudflare hesabı yoksa LibreTranslate'e otomatik olarak düşülür.")
                                .font(FR.Font.text(11))
                                .foregroundStyle(FR.Color.ink3)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("CLOUDFLARE API")
                            .font(FR.Font.text(11, weight: .bold))
                            .tracking(0.5)
                            .foregroundStyle(FR.Color.ink3)
                            .padding(.horizontal, 4)

                        labeledField(label: "Account ID", text: $accountId,
                                     placeholder: "abc1234…", monospaced: true)
                        labeledField(label: "API Token",  text: $token,
                                     placeholder: "Workers AI okuma yetkili token",
                                     monospaced: true, secure: true)

                        if let status = testStatus {
                            Text(status)
                                .font(FR.Font.text(11))
                                .foregroundStyle(status.hasPrefix("✓") ? FR.Color.success : FR.Color.error)
                                .padding(.horizontal, 4)
                        }

                        HStack(spacing: 8) {
                            FRGhostButton(title: testing ? "Test ediliyor…" : "Test et",
                                          systemSymbol: "checkmark.shield") {
                                Task { await runTest() }
                            }
                            .disabled(accountId.isEmpty || token.isEmpty || testing)

                            if translator.hasCredentials {
                                FRGhostButton(title: "Sil", systemSymbol: "trash") {
                                    translator.clearCredentials()
                                    accountId = ""; token = ""
                                    testStatus = nil
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .background(FR.Color.bg.ignoresSafeArea())
        .onAppear {
            accountId = translator.accountId ?? ""
            token = translator.token ?? ""
        }
    }

    private func labeledField(label: String, text: Binding<String>, placeholder: String,
                              monospaced: Bool = false, secure: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(FR.Font.text(11, weight: .semibold))
                .foregroundStyle(FR.Color.ink3)
            Group {
                if secure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
            }
            .font(monospaced ? FR.Font.mono(13) : FR.Font.text(14))
            .padding(12)
            .background(FR.Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(FR.Color.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func runTest() async {
        testing = true
        translator.setCredentials(accountId: accountId, token: token)
        let result = await translator.toEnglish("Merhaba, sinematik altın ışık")
        testStatus = (result.lowercased().contains("hello") || result.lowercased().contains("cinematic"))
            ? "✓ Çeviri çalışıyor: \"\(result)\""
            : "Çeviri başarısız oldu — kimlik bilgilerini kontrol et"
        testing = false
    }
}

struct FRSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { isOn.toggle() }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule().fill(isOn ? FR.Color.flame500 : FR.Color.line2)
                    .frame(width: 44, height: 26)
                Circle().fill(.white)
                    .frame(width: 22, height: 22)
                    .padding(.horizontal, 2)
                    .shadow(color: .black.opacity(0.18), radius: 1.5, x: 0, y: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
