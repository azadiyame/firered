import SwiftUI

struct EditorScreen: View {
    @EnvironmentObject var app: AppState
    @StateObject private var gpu = GPUEditorService.shared

    var initialTool: AITool? = nil
    var onClose: () -> Void = {}

    private struct EditorTool: Identifiable {
        let id = UUID()
        let symbol: String
        let title: String
        let isAI: Bool
    }

    private let tools: [EditorTool] = [
        .init(symbol: "crop",                                title: "Kırp",      isAI: false),
        .init(symbol: "slider.horizontal.3",                 title: "Ayarla",    isAI: false),
        .init(symbol: "camera.filters",                      title: "Filtre",    isAI: false),
        .init(symbol: "square.dashed",                       title: "Arka Plan", isAI: true),
        .init(symbol: "eraser",                              title: "Sil",       isAI: true),
        .init(symbol: "arrow.up.left.and.arrow.down.right",  title: "Büyüt",     isAI: true),
        .init(symbol: "person.crop.circle",                  title: "Yüz",       isAI: true),
        .init(symbol: "paintpalette",                        title: "Renk",      isAI: true)
    ]

    @State private var selectedToolIndex = 1

    @State private var brightness: Double = 12
    @State private var contrast: Double   = -5
    @State private var saturation: Double = 22
    @State private var temperature: Double = 0
    @State private var processing = false
    @State private var processingMessage = ""

    var body: some View {
        ZStack {
            FR.Color.editorBg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                canvas
                adjustPanel
                toolStrip
            }
        }
        .preferredColorScheme(.dark)
        .task { await gpu.ping() }
        .overlay {
            if processing {
                processingOverlay
            }
        }
    }

    private var topBar: some View {
        HStack {
            iconBar(symbol: "xmark") { onClose() }
            Spacer()
            HStack(spacing: 6) {
                iconBar(symbol: "arrow.uturn.backward")
                iconBar(symbol: "arrow.uturn.forward")
            }
            Spacer()
            Button {
                // save action
            } label: {
                Text("Kaydet")
                    .font(FR.Font.display(14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16).frame(height: 36)
                    .background(FR.Gradient.flame)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func iconBar(symbol: String, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.white.opacity(0.10))
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 36, height: 36)
        }
    }

    private var canvas: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                FRPhoto(hue: 28, sat: 70, light: 58)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: .black.opacity(0.4), radius: 20, x: 0, y: 16)

                VStack {
                    HStack {
                        infoBadge("4032 × 3024")
                        Spacer()
                        infoBadge("RAW")
                    }.padding(12)
                    Spacer()
                }

                ZStack {
                    Circle().fill(.white.opacity(0.14))
                    Image(systemName: "rectangle.split.2x1")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)
                }
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(.white.opacity(0.18), lineWidth: 1))
                .padding(.leading, 16).padding(.bottom, 16)
            }
            .aspectRatio(4.0/5.0, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .padding(.horizontal, 16)
    }

    private func infoBadge(_ text: String) -> some View {
        Text(text)
            .font(FR.Font.mono(10, weight: .medium))
            .tracking(0.4)
            .foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.black.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private var adjustPanel: some View {
        VStack(spacing: 6) {
            slider("Parlaklık", value: $brightness)
            slider("Kontrast", value: $contrast)
            slider("Doygunluk", value: $saturation)
            slider("Sıcaklık", value: $temperature)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func slider(_ label: String, value: Binding<Double>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(FR.Font.text(11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text("\(value.wrappedValue >= 0 ? "+" : "")\(Int(value.wrappedValue))")
                    .font(FR.Font.mono(11, weight: .medium))
                    .foregroundStyle(value.wrappedValue != 0 ? FR.Color.flame400 : .white.opacity(0.5))
            }

            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.12)).frame(height: 3)

                Rectangle().fill(.white.opacity(0.3)).frame(width: 1, height: 5)
                    .frame(maxWidth: .infinity, alignment: .center)

                GeometryReader { g in
                    let half = g.size.width / 2
                    let mag = abs(value.wrappedValue) / 100 * half
                    let isNeg = value.wrappedValue < 0
                    Capsule().fill(FR.Color.flame500)
                        .frame(width: mag, height: 3)
                        .offset(x: isNeg ? half - mag : half)

                    Circle().fill(.white)
                        .frame(width: 11, height: 11)
                        .offset(x: half + (value.wrappedValue / 100 * half) - 5.5, y: -4)
                        .shadow(color: .black.opacity(0.4), radius: 1, x: 0, y: 1)
                        .gesture(
                            DragGesture()
                                .onChanged { drag in
                                    let raw = (drag.location.x - half) / half * 100
                                    value.wrappedValue = max(-100, min(100, raw))
                                }
                        )
                }
                .frame(height: 11)
            }
            .frame(height: 11)
        }
    }

    private var toolStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(tools.enumerated()), id: \.element.id) { idx, tool in
                    Button {
                        selectedToolIndex = idx
                        if tool.isAI { runAI(tool: tool) }
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            VStack(spacing: 4) {
                                Image(systemName: tool.symbol)
                                    .font(.system(size: 18, weight: .medium))
                                Text(tool.title)
                                    .font(FR.Font.text(10, weight: .semibold))
                            }
                            .foregroundStyle(idx == selectedToolIndex ? FR.Color.flame400 : .white)
                            .frame(minWidth: 64)
                            .padding(.vertical, 10).padding(.horizontal, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(idx == selectedToolIndex ? FR.Color.flame500.opacity(0.18) : .clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(idx == selectedToolIndex ? FR.Color.flame500.opacity(0.4) : .clear, lineWidth: 1)
                            )

                            if tool.isAI {
                                Circle().fill(FR.Color.flame500)
                                    .frame(width: 5, height: 5)
                                    .offset(x: -6, y: 4)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
        }
        .overlay(alignment: .top) {
            Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
        }
        .padding(.bottom, 28)
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView().controlSize(.large).tint(FR.Color.flame400)
                Text(processingMessage)
                    .font(FR.Font.display(16, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Bu işlem birkaç saniye sürebilir")
                    .font(FR.Font.text(11))
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(28)
            .background(.black.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    private func runAI(tool: EditorTool) {
        guard let mappedOp = mapOperation(tool.title) else { return }
        guard app.consumeCredit() else { return }

        processingMessage = "\(tool.title) uygulanıyor…"
        processing = true

        let placeholder = makePlaceholderImage()

        Task {
            defer { Task { @MainActor in self.processing = false } }
            do {
                _ = try await gpu.process(image: placeholder, op: mappedOp)
            } catch {
                gpu.lastError = (error as? GPUEditError).map(humanError) ?? error.localizedDescription
            }
        }
    }

    private func mapOperation(_ title: String) -> AIOperation? {
        switch title {
        case "Arka Plan": return .removeBackground
        case "Sil":       return .removeObject
        case "Büyüt":     return .upscale
        case "Yüz":       return .portraitRetouch
        case "Renk":      return .colorize
        default:          return nil
        }
    }

    private func humanError(_ e: GPUEditError) -> String {
        switch e {
        case .invalidImage: return "Görüntü işlenemedi"
        case .unreachable: return "Bağlantı kurulamadı"
        case .decodeFailed: return "Sonuç çözümlenemedi"
        case .server: return "Sunucu yanıt vermedi"
        }
    }

    private func makePlaceholderImage() -> UIImage {
        let size = CGSize(width: 512, height: 640)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            UIColor(red: 0.95, green: 0.55, blue: 0.30, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }
}
