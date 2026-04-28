import SwiftUI
import PhotosUI

struct PromptComposerScreen: View {
    @EnvironmentObject var app: AppState
    @StateObject private var gpu = GPUEditorService.shared
    var onClose: () -> Void = {}

    enum Phase {
        case picking
        case composing(UIImage)
        case processing(UIImage)
        case result(original: UIImage, output: UIImage, ms: Int)
        case error(UIImage, String)
    }

    @State private var phase: Phase = .picking
    @State private var photoItem: PhotosPickerItem?
    @State private var prompt: String = ""
    @State private var denoise: Double = 0.55
    @FocusState private var promptFocused: Bool

    private let suggestions: [String] = [
        "Sinematik altın ışık, yumuşak gölgeler",
        "Suluboya illüstrasyon stili",
        "Cyberpunk neon ışıkları, gece şehri",
        "Yağlıboya tablo, klasik stil",
        "Vintage film grenli, sıcak tonlar",
        "Anime stil, parlak renkler"
    ]

    var body: some View {
        ZStack {
            FR.Color.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                content
            }
        }
        .task { await gpu.ping() }
    }

    private var topBar: some View {
        HStack {
            FRRoundIconButton(symbol: "xmark", iconSize: 16) { onClose() }
            Spacer()
            Text(phaseTitle)
                .font(FR.Font.display(17, weight: .bold))
                .foregroundStyle(FR.Color.ink)
            Spacer()
            // mirror to balance the close button
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var phaseTitle: String {
        switch phase {
        case .picking: return "Fotoğraf Seç"
        case .composing: return "Prompt Yaz"
        case .processing: return "İşleniyor…"
        case .result: return "Hazır"
        case .error: return "Hata"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .picking:           pickerView
        case .composing(let img): composeView(image: img)
        case .processing(let img): processingView(image: img)
        case .result(let o, let r, let ms): resultView(original: o, output: r, ms: ms)
        case .error(let img, let msg): errorView(image: img, message: msg)
        }
    }

    // MARK: - Phase: Picking

    private var pickerView: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(FR.Color.flame50)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(FR.Color.flame200, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    )

                VStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(FR.Gradient.flame)
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 88, height: 88)
                    .frFlameShadow()

                    Text("Bir fotoğraf seç")
                        .font(FR.Font.h3)
                        .foregroundStyle(FR.Color.ink)
                    Text("Galeriden bir görsel seç,\nardından prompt yaz.")
                        .font(FR.Font.bodySm)
                        .foregroundStyle(FR.Color.ink2)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(height: 280)
            .padding(.horizontal, 24)

            Spacer()

            PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                HStack(spacing: 8) {
                    Image(systemName: "photo.fill.on.rectangle.fill")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Galeriyi aç")
                        .font(FR.Font.display(16, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(FR.Gradient.flame)
                .clipShape(Capsule())
                .frFlameShadow()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run { phase = .composing(image) }
                    }
                }
            }
        }
    }

    // MARK: - Phase: Composing

    private func composeView(image: UIImage) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .frPopShadow()

                FRCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles").foregroundStyle(FR.Color.flame600)
                            Text("Prompt").font(FR.Font.text(13, weight: .bold))
                                .foregroundStyle(FR.Color.ink)
                            Spacer()
                            HStack(spacing: 3) {
                                FireCoin(size: 14)
                                Text("1").font(FR.Font.text(12, weight: .bold))
                                    .foregroundStyle(FR.Color.flame600)
                            }
                        }

                        TextField(
                            "Örn: Sinematik altın ışık, yumuşak gölgeler…",
                            text: $prompt,
                            axis: .vertical
                        )
                        .font(FR.Font.body)
                        .foregroundStyle(FR.Color.ink)
                        .lineLimit(3...6)
                        .focused($promptFocused)
                        .padding(12)
                        .background(FR.Color.bg)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(FR.Color.line, lineWidth: 1)
                        )
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("ÖNERİLER")
                        .font(FR.Font.text(11, weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(FR.Color.ink3)
                    FlowLayout(spacing: 8) {
                        ForEach(suggestions, id: \.self) { s in
                            Button { prompt = s } label: {
                                Text(s)
                                    .font(FR.Font.text(12, weight: .semibold))
                                    .foregroundStyle(FR.Color.ink2)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(FR.Color.surface)
                                    .overlay(Capsule().stroke(FR.Color.line, lineWidth: 1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                FRCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Etki gücü").font(FR.Font.text(13, weight: .bold))
                                .foregroundStyle(FR.Color.ink)
                            Spacer()
                            Text("\(Int(denoise * 100))%")
                                .font(FR.Font.mono(12, weight: .medium))
                                .foregroundStyle(FR.Color.flame600)
                        }
                        Slider(value: $denoise, in: 0.2...0.9)
                            .tint(FR.Color.flame500)
                        Text("Düşük = orijinale yakın, yüksek = yaratıcı")
                            .font(FR.Font.text(11))
                            .foregroundStyle(FR.Color.ink3)
                    }
                }

                FRPrimaryButton(
                    title: app.credits > 0 ? "Üret · 1 kredi" : "Kredi gerekli",
                    icon: "wand.and.stars",
                    height: 56, fontSize: 17
                ) {
                    submit(image: image)
                }
                .opacity((app.credits > 0 && !prompt.trimmingCharacters(in: .whitespaces).isEmpty) ? 1 : 0.5)
                .disabled(app.credits <= 0 || prompt.trimmingCharacters(in: .whitespaces).isEmpty)

            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }

    // MARK: - Phase: Processing

    private func processingView(image: UIImage) -> some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: 320)
                    .blur(radius: 8)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .frPopShadow()
                    .overlay(RoundedRectangle(cornerRadius: 20).fill(.black.opacity(0.3)))

                VStack(spacing: 14) {
                    ProgressView().controlSize(.large).tint(.white)
                    Text("AI üretim yapılıyor…")
                        .font(FR.Font.display(16, weight: .semibold))
                        .foregroundStyle(.white)
                    if !prompt.isEmpty {
                        Text("\"\(prompt.prefix(60))\"")
                            .font(FR.Font.text(12))
                            .foregroundStyle(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                }
            }
            .padding(.horizontal, 20)

            HStack(spacing: 8) {
                ProgressView().controlSize(.small).tint(FR.Color.flame500)
                Text("Sunucu çalışıyor — bu işlem birkaç saniye sürebilir")
                    .font(FR.Font.text(12, weight: .semibold))
                    .foregroundStyle(FR.Color.ink2)
            }

            Spacer()
        }
    }

    // MARK: - Phase: Result

    private func resultView(original: UIImage, output: UIImage, ms: Int) -> some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        thumb(original, label: "ÖNCE")
                        thumb(output, label: "SONRA", primary: true)
                    }
                    .padding(.horizontal, 20)

                    HStack(spacing: 6) {
                        Image(systemName: "bolt.fill").foregroundStyle(FR.Color.flame500)
                        Text(String(format: "%.1fs · GPU", Double(ms) / 1000))
                            .font(FR.Font.mono(12, weight: .medium))
                            .foregroundStyle(FR.Color.ink2)
                    }

                    if !prompt.isEmpty {
                        FRCard(padding: 12) {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(FR.Color.flame600)
                                Text(prompt)
                                    .font(FR.Font.text(13))
                                    .foregroundStyle(FR.Color.ink2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.vertical, 8)
            }

            VStack(spacing: 8) {
                FRPrimaryButton(title: "Kaydet ve bitir", icon: "square.and.arrow.down") {
                    if case let .result(_, output, _) = phase {
                        Task {
                            // Also save to user's Photos library so it survives app deletion.
                            let result = await PhotoLibraryService.shared.save(output)
                            let identifier: String? = {
                                if case let .saved(id) = result { return id }
                                return nil
                            }()
                            app.saveEdit(output, label: prompt, photoLibraryId: identifier)
                            app.selectedTab = .gallery
                            onClose()
                        }
                    } else {
                        onClose()
                    }
                }
                HStack(spacing: 8) {
                    FRGhostButton(title: "Tekrar üret", systemSymbol: "arrow.clockwise") {
                        if app.credits > 0 {
                            app.consumeCredit()
                            phase = .processing(original)
                            Task { await runImg2Img(image: original, userPrompt: prompt) }
                        }
                    }
                    FRGhostButton(title: "Yeni fotoğraf", systemSymbol: "photo") {
                        photoItem = nil
                        prompt = ""
                        phase = .picking
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    private func thumb(_ img: UIImage, label: String, primary: Bool = false) -> some View {
        // Constrain via a flexible host (RoundedRectangle) and place the image as overlay,
        // so the HStack distributes width evenly and overflow is clipped by the host's shape.
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(FR.Color.surface2)
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .overlay {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(primary ? FR.Color.flame500 : FR.Color.line, lineWidth: primary ? 2 : 1)
            )
            .overlay(alignment: .bottomLeading) {
                Text(label)
                    .font(FR.Font.text(10, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(primary ? FR.Color.flame500 : Color.black.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .padding(8)
            }
    }

    // MARK: - Phase: Error

    private func errorView(image: UIImage, message: String) -> some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44, weight: .medium))
                .foregroundStyle(FR.Color.warn)
            Text("Üretim başarısız oldu")
                .font(FR.Font.h3)
                .foregroundStyle(FR.Color.ink)
            Text(message)
                .font(FR.Font.bodySm)
                .foregroundStyle(FR.Color.ink2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            HStack(spacing: 8) {
                FRGhostButton(title: "Geri", systemSymbol: "arrow.uturn.backward") {
                    phase = .composing(image)
                }
                FRPrimaryButton(title: "Tekrar dene", icon: "arrow.clockwise") {
                    phase = .processing(image)
                    Task { await runImg2Img(image: image, userPrompt: prompt) }
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    // MARK: - Submit

    private func submit(image: UIImage) {
        guard app.credits > 0 else { return }
        let cleanPrompt = prompt.trimmingCharacters(in: .whitespaces)
        guard !cleanPrompt.isEmpty else { return }
        promptFocused = false
        app.consumeCredit()
        phase = .processing(image)
        Task { await runImg2Img(image: image, userPrompt: cleanPrompt) }
    }

    private func runImg2Img(image: UIImage, userPrompt: String) async {
        // Auto-translate the prompt to English in the background — diffusion models
        // give noticeably better results in English. The user always sees their original.
        let englishPrompt = await TranslatorService.shared.toEnglish(userPrompt)

        do {
            let result = try await gpu.img2img(image: image, prompt: englishPrompt, denoise: denoise)
            phase = .result(original: image, output: result.image, ms: result.durationMs)
        } catch let err as GPUEditError {
            phase = .error(image, humanError(err))
        } catch {
            phase = .error(image, error.localizedDescription)
        }
    }

    private func humanError(_ e: GPUEditError) -> String {
        switch e {
        case .invalidImage:
            return "Görsel okunamadı."
        case .unreachable:
            return "Sunucuya bağlanılamadı. İnternet bağlantını kontrol et."
        case .decodeFailed:
            return "Sonuç işlenemedi. Lütfen tekrar dene."
        case .server(let code, _):
            // Never expose the internal error body — it can include host names.
            switch code {
            case 429: return "Çok fazla istek. Birkaç saniye bekleyip tekrar dene."
            case 500..<600: return "Sunucu meşgul. Birkaç saniye sonra tekrar dene."
            default: return "Şu an üretim yapılamadı. Lütfen tekrar dene."
            }
        }
    }
}

// Simple wrap-flow layout for the suggestion chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var width: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxWidth {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
            width = max(width, x)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width - bounds.minX > maxWidth {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
    }
}
